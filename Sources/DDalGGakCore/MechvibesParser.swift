import Foundation

public struct MechvibesSoundpack: Codable, Sendable, Identifiable, Equatable {
    public var id: String
    public let name: String
    public let keyDefineType: String?
    public let sound: String? // Default sound file
    public let defines: [String: String]? // Keycode -> audio file name

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case keyDefineType = "key_define_type"
        case sound
        case defines
    }
}

public struct MechvibesParser {
    public static func parse(configURL: URL) throws -> MechvibesSoundpack {
        let data = try Data(contentsOf: configURL)
        let decoder = JSONDecoder()
        var pack = try decoder.decode(MechvibesSoundpack.self, from: data)
        // Ensure ID is not empty
        if pack.id.isEmpty {
            pack.id = configURL.deletingLastPathComponent().lastPathComponent
        }
        return pack
    }
}
