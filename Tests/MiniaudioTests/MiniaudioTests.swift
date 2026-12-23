// SPDX-License-Identifier: Apache-2.0
import CNashiAudio
import XCTest

final class MiniaudioTests: XCTestCase {
    func testDecodesWAVFromMemoryAndRefusesOtherBytes() {
        // A 16-bit stereo WAV of two frames at 8000 Hz.
        let samples: [Int16] = [0, 16384, -16384, -32768]
        var wav: [UInt8] = []
        func text(_ value: String) { wav += Array(value.utf8) }
        func half(_ value: UInt16) { wav += [UInt8(value & 0xff), UInt8(value >> 8)] }
        func word(_ value: UInt32) { half(UInt16(value & 0xffff)); half(UInt16(value >> 16)) }
        text("RIFF"); word(44); text("WAVE")
        text("fmt "); word(16); half(1); half(2); word(8000); word(32000); half(4); half(16)
        text("data"); word(8)
        samples.forEach { half(UInt16(bitPattern: $0)) }

        var clip = NashiAudioClip()
        XCTAssertEqual(nashi_audio_decode(wav, wav.count, &clip), 0)
        XCTAssertEqual(clip.frames, 2)
        XCTAssertEqual(clip.channels, 2)
        XCTAssertEqual(clip.sample_rate, 8000)
        if let decoded = clip.samples, clip.frames == 2, clip.channels == 2 {
            XCTAssertEqual(Array(UnsafeBufferPointer(start: decoded, count: 4)), [0, 0.5, -0.5, -1])
        } else {
            XCTFail("no samples")
        }
        nashi_audio_clip_free(&clip)
        XCTAssertNil(clip.samples)
        XCTAssertEqual(clip.frames, 0)

        let other = [UInt8](repeating: 0x41, count: 64)
        XCTAssertLessThan(nashi_audio_decode(other, other.count, &clip), 0)
        XCTAssertNil(clip.samples)
        XCTAssertEqual(clip.frames, 0)
    }
}
