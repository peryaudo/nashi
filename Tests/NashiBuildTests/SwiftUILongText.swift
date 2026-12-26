// SPDX-License-Identifier: Apache-2.0
// The processor time of the first and of a repeated layout of a long Japanese text
// (docs/spec/SwiftUI/TextLineBreaks.md).
import Glibc
import SwiftUI
import UIKit

private func processorTime() -> Double {
    var time = timespec()
    precondition(clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &time) == 0)
    return Double(time.tv_sec) + Double(time.tv_nsec) / 1e9
}

@main private struct LongText {
    @MainActor static func main() {
        let sentence = "火山灰の地層を顕微鏡で調べると、「軽石」や鉱物の粒がbasaltの破片と混じり、約7kmの範囲に積もっている。"
        let long = String(String(repeating: sentence, count: 2000 / sentence.count + 1).prefix(2000))
        precondition(long.count == 2000)
        func size(_ string: String, height: CGFloat = .greatestFiniteMagnitude) -> CGSize {
            UIHostingController(rootView: Text(verbatim: string).font(.system(size: 17)))
                .sizeThatFits(in: CGSize(width: 300, height: height))
        }
        // Loads the fonts.
        _ = size(sentence)
        let start = processorTime()
        let first = size(long)
        let made = processorTime()
        let second = size(long)
        let asked = processorTime()
        precondition(first == second)
        // A dimension left unspecified, as a scroll view proposes its height.
        let open = size(long, height: .nan)
        let opened = processorTime()
        let reopened = size(long, height: .nan)
        let done = processorTime()
        precondition(open == first && reopened == first)
        print(Double(first.width), Double(first.height), made - start, asked - made, opened - asked, done - opened)
    }
}
