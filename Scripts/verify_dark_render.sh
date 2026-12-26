#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  printf 'usage: %s path/to/render.png\n' "$0" >&2
  exit 2
fi

PNG_PATH="$1"
[[ -f "$PNG_PATH" ]] || {
  printf 'verify_dark_render: missing render: %s\n' "$PNG_PATH" >&2
  exit 1
}

SWIFT_FILE="$(mktemp "${TMPDIR:-/tmp}/ddalggak-dark-render.XXXXXX.swift")"
trap 'rm -f "$SWIFT_FILE"' EXIT

cat > "$SWIFT_FILE" <<'SWIFT'
import AppKit
import Foundation

let arguments = CommandLine.arguments
guard arguments.count == 2 else {
    fputs("verify_dark_render: expected one PNG path\n", stderr)
    exit(2)
}

let url = URL(fileURLWithPath: arguments[1])
guard let image = NSImage(contentsOf: url),
      let tiffData = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiffData) else {
    fputs("verify_dark_render: unreadable PNG\n", stderr)
    exit(1)
}

let width = bitmap.pixelsWide
let height = bitmap.pixelsHigh
guard width >= 320, height >= 360 else {
    fputs("verify_dark_render: render is too small: \(width)x\(height)\n", stderr)
    exit(1)
}

let stepX = max(1, width / 48)
let stepY = max(1, height / 48)
var luminanceTotal = 0.0
var brightSamples = 0
var darkSamples = 0
var sampleCount = 0

for y in stride(from: 0, to: height, by: stepY) {
    for x in stride(from: 0, to: width, by: stepX) {
        guard let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else {
            continue
        }
        let luminance = 0.2126 * color.redComponent + 0.7152 * color.greenComponent + 0.0722 * color.blueComponent
        luminanceTotal += luminance
        sampleCount += 1
        if luminance < 0.18 {
            darkSamples += 1
        }
        if luminance > 0.70 {
            brightSamples += 1
        }
    }
}

guard sampleCount > 0 else {
    fputs("verify_dark_render: no pixels sampled\n", stderr)
    exit(1)
}

let averageLuminance = luminanceTotal / Double(sampleCount)
let darkRatio = Double(darkSamples) / Double(sampleCount)
let brightRatio = Double(brightSamples) / Double(sampleCount)

guard averageLuminance < 0.22, darkRatio > 0.72, brightRatio > 0.01 else {
    fputs(
        String(
            format: "verify_dark_render: expected dark readable UI, got avg=%.3f dark=%.3f bright=%.3f\n",
            averageLuminance,
            darkRatio,
            brightRatio
        ),
        stderr
    )
    exit(1)
}

print(
    String(
        format: "verify_dark_render: passed avg=%.3f dark=%.3f bright=%.3f size=%dx%d",
        averageLuminance,
        darkRatio,
        brightRatio,
        width,
        height
    )
)
SWIFT

/usr/bin/swift "$SWIFT_FILE" "$PNG_PATH"
