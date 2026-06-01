import AppKit
import CryptoKit
import Foundation

struct ReleaseUpdateEndpoints: Equatable {
    let baseURL: URL

    var archiveURL: URL {
        baseURL.appendingPathComponent("DDalGGak.zip", isDirectory: false)
    }

    var checksumURL: URL {
        baseURL.appendingPathComponent("SHA256SUMS", isDirectory: false)
    }
}

enum ReleaseChecksum {
    static func parseDDalGGakZipChecksum(from text: String) throws -> String {
        for line in text.split(whereSeparator: \.isNewline) {
            let fields = line.split(whereSeparator: \.isWhitespace)
            guard fields.count >= 2 else {
                continue
            }
            let checksum = String(fields[0])
            let fileName = fields[1].trimmingCharacters(in: CharacterSet(charactersIn: "*"))
            if fileName == "DDalGGak.zip", checksum.range(of: #"^[a-fA-F0-9]{64}$"#, options: .regularExpression) != nil {
                return checksum.lowercased()
            }
        }
        throw ReleaseUpdateError.invalidChecksumFile
    }

    static func sha256Hex(for fileURL: URL) throws -> String {
        let data = try Data(contentsOf: fileURL)
        return SHA256.hash(data: data)
            .map { String(format: "%02x", $0) }
            .joined()
    }
}

enum ReleaseUpdateError: LocalizedError {
    case invalidResponse(URL)
    case invalidChecksumFile
    case checksumMismatch(expected: String, actual: String)
    case appNotPackaged
    case appDirectoryNotWritable(String)
    case missingUpdatedApp
    case helperLaunchFailed

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            "Release download failed"
        case .invalidChecksumFile:
            "Release checksum file is invalid"
        case .checksumMismatch:
            "Downloaded release checksum did not match"
        case .appNotPackaged:
            "Updates work only from DDalGGak.app"
        case let .appDirectoryNotWritable(path):
            "Cannot replace app in \(path)"
        case .missingUpdatedApp:
            "Downloaded release did not contain DDalGGak.app"
        case .helperLaunchFailed:
            "Could not start update helper"
        }
    }
}

struct ReleaseUpdater {
    let endpoints: ReleaseUpdateEndpoints
    let fileManager: FileManager

    init(
        endpoints: ReleaseUpdateEndpoints = ReleaseUpdateEndpoints(baseURL: DDalGGakLinks.latestDownloadBase),
        fileManager: FileManager = .default
    ) {
        self.endpoints = endpoints
        self.fileManager = fileManager
    }

    func downloadInstallAndRelaunch() async throws {
        let tempRoot = fileManager.temporaryDirectory
            .appendingPathComponent("DDalGGakUpdate-\(UUID().uuidString)", isDirectory: true)
        try fileManager.createDirectory(at: tempRoot, withIntermediateDirectories: true)

        let archiveURL = tempRoot.appendingPathComponent("DDalGGak.zip")
        let checksumURL = tempRoot.appendingPathComponent("SHA256SUMS")
        try await download(from: endpoints.archiveURL, to: archiveURL)
        try await download(from: endpoints.checksumURL, to: checksumURL)

        let expectedChecksum = try ReleaseChecksum.parseDDalGGakZipChecksum(from: String(contentsOf: checksumURL, encoding: .utf8))
        let actualChecksum = try ReleaseChecksum.sha256Hex(for: archiveURL)
        guard expectedChecksum == actualChecksum else {
            throw ReleaseUpdateError.checksumMismatch(expected: expectedChecksum, actual: actualChecksum)
        }

        let extractedURL = tempRoot.appendingPathComponent("extracted", isDirectory: true)
        try fileManager.createDirectory(at: extractedURL, withIntermediateDirectories: true)
        try runProcess(executablePath: "/usr/bin/ditto", arguments: ["-x", "-k", archiveURL.path, extractedURL.path])
        let updatedAppURL = try findUpdatedApp(in: extractedURL)
        try launchInstallHelper(updatedAppURL: updatedAppURL, tempRoot: tempRoot)
    }

    private func download(from sourceURL: URL, to destinationURL: URL) async throws {
        let (downloadedURL, response) = try await URLSession.shared.download(from: sourceURL)
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw ReleaseUpdateError.invalidResponse(sourceURL)
        }
        try? fileManager.removeItem(at: destinationURL)
        try fileManager.moveItem(at: downloadedURL, to: destinationURL)
    }

    private func findUpdatedApp(in extractedURL: URL) throws -> URL {
        let directAppURL = extractedURL.appendingPathComponent("DDalGGak.app", isDirectory: true)
        if isValidAppBundle(directAppURL, under: extractedURL) {
            return directAppURL
        }

        guard let enumerator = fileManager.enumerator(
            at: extractedURL,
            includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey],
            options: [.skipsHiddenFiles]
        ) else {
            throw ReleaseUpdateError.missingUpdatedApp
        }

        for case let candidate as URL in enumerator where candidate.lastPathComponent == "DDalGGak.app" {
            if isValidAppBundle(candidate, under: extractedURL) {
                return candidate
            }
        }
        throw ReleaseUpdateError.missingUpdatedApp
    }

    private func isValidAppBundle(_ appURL: URL, under rootURL: URL) -> Bool {
        guard appURL.standardizedFileURL.path.hasPrefix(rootURL.standardizedFileURL.path + "/") else {
            return false
        }
        let values = try? appURL.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey])
        guard values?.isDirectory == true, values?.isSymbolicLink != true else {
            return false
        }
        let executableURL = appURL.appendingPathComponent("Contents/MacOS/DDalGGak", isDirectory: false)
        return fileManager.isExecutableFile(atPath: executableURL.path)
    }

    private func launchInstallHelper(updatedAppURL: URL, tempRoot: URL) throws {
        let currentAppURL = Bundle.main.bundleURL
        guard currentAppURL.pathExtension == "app" else {
            throw ReleaseUpdateError.appNotPackaged
        }
        let installDirectoryURL = currentAppURL.deletingLastPathComponent()
        guard fileManager.isWritableFile(atPath: installDirectoryURL.path) else {
            throw ReleaseUpdateError.appDirectoryNotWritable(installDirectoryURL.path)
        }

        let helperURL = tempRoot.appendingPathComponent("install-update.zsh")
        let backupURL = tempRoot.appendingPathComponent("DDalGGak.previous.app", isDirectory: true)
        try installHelperScript.write(to: helperURL, atomically: true, encoding: .utf8)
        try fileManager.setAttributes([.posixPermissions: 0o700], ofItemAtPath: helperURL.path)

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = [
            helperURL.path,
            currentAppURL.path,
            updatedAppURL.path,
            backupURL.path,
            String(ProcessInfo.processInfo.processIdentifier),
            tempRoot.path
        ]
        do {
            try process.run()
        } catch {
            throw ReleaseUpdateError.helperLaunchFailed
        }
    }

    private func runProcess(executablePath: String, arguments: [String]) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executablePath)
        process.arguments = arguments
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            throw ReleaseUpdateError.missingUpdatedApp
        }
    }

    private var installHelperScript: String {
        """
        #!/bin/zsh
        set -euo pipefail

        current_app="$1"
        updated_app="$2"
        backup_app="$3"
        parent_pid="$4"
        temp_root="$5"

        for _ in {1..80}; do
          if ! kill -0 "$parent_pid" 2>/dev/null; then
            break
          fi
          sleep 0.1
        done

        rm -rf "$backup_app"
        if [[ -e "$current_app" ]]; then
          mv "$current_app" "$backup_app"
        fi
        /usr/bin/ditto "$updated_app" "$current_app"
        /usr/bin/open "$current_app"
        rm -rf "$backup_app"
        rm -rf "$temp_root"
        """
    }
}
