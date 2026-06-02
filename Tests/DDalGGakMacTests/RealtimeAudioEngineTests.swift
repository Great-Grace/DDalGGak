import XCTest
import DDalGGakRealtime

final class RealtimeAudioEngineTests: XCTestCase {
    func testGivenQueuedProfileWhenRenderingThenWritesSampleToAllChannels() {
        guard let engine = DDGRealtimeAudioCreate(1, 4) else {
            return XCTFail("expected realtime engine allocation")
        }
        defer {
            DDGRealtimeAudioDestroy(engine)
        }

        let samples: [Float] = [0.5, -0.25]
        let setResult = samples.withUnsafeBufferPointer { buffer in
            DDGRealtimeAudioSetSample(engine, 0, 0, buffer.baseAddress, UInt32(buffer.count))
        }
        XCTAssertEqual(setResult, 1)
        XCTAssertEqual(DDGRealtimeAudioSampleCount(engine, 0), 1)
        XCTAssertEqual(DDGRealtimeAudioEnqueue(engine, 0), 1)

        var left = [Float](repeating: -1, count: 4)
        var right = [Float](repeating: -1, count: 4)
        left.withUnsafeMutableBufferPointer { leftBuffer in
            right.withUnsafeMutableBufferPointer { rightBuffer in
                let channels = [leftBuffer.baseAddress, rightBuffer.baseAddress]
                channels.withUnsafeBufferPointer { channelBuffer in
                    DDGRealtimeAudioRenderPlanar(engine, channelBuffer.baseAddress, 2, 4)
                }
            }
        }

        assertFloatArrayEqual(left, [0.36, -0.18, 0, 0], accuracy: 0.0001)
        assertFloatArrayEqual(right, [0.36, -0.18, 0, 0], accuracy: 0.0001)
        XCTAssertEqual(DDGRealtimeAudioDroppedTriggerCount(engine), 0)
    }

    private func assertFloatArrayEqual(_ actual: [Float], _ expected: [Float], accuracy: Float, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(actual.count, expected.count, file: file, line: line)
        for (actualValue, expectedValue) in zip(actual, expected) {
            XCTAssertEqual(actualValue, expectedValue, accuracy: accuracy, file: file, line: line)
        }
    }
}
