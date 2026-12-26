// SPDX-License-Identifier: Apache-2.0

// What `nashi audio` reads of a running app (docs/spec/NashiHost/SessionRequests.md, "Audio").
import Foundation

struct AudioReport: Encodable {
    struct Session: Encodable {
        let category: String
        let mode: String
        let isActive: Bool
    }
    struct Player: Encodable {
        let file: String?
        let data: Bool?
        let isPlaying: Bool
        let currentTime: Double
        let duration: Double
        let volume: Float
        let numberOfLoops: Int
        let reachedEnd: Bool
    }
    let session: Session
    let players: [Player]
}

extension AVAudioSession {
    // UIKit calls this by its name; it is empty only if the report cannot be written.
    @objc(nashiAudioReport)
    private class func audioReport() -> NSString {
        let report = AudioReport(session: sharedInstance().reported, players: AVAudioPlayer.living.map(\.reported))
        let encoder = JSONEncoder()
        encoder.nonConformingFloatEncodingStrategy = .convertToString(positiveInfinity: "+Infinity",
                                                                      negativeInfinity: "-Infinity", nan: "NaN")
        guard let data = try? encoder.encode(report) else { return "" }
        return String(decoding: data, as: UTF8.self) as NSString
    }
}
