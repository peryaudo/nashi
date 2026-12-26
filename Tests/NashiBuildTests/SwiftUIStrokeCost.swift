// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit
import Glibc

// A stroked continuous corner costs at most three times what the circular outline of the same size and line
// does, and a picture asked for again is not rasterized anew. Costs are processor time of this process.
@main @MainActor struct StrokeCost {
    static func processorTime() -> Double {
        var time = timespec()
        precondition(clock_gettime(CLOCK_PROCESS_CPUTIME_ID, &time) == 0)
        return Double(time.tv_sec) * 1000 + Double(time.tv_nsec) / 1e6
    }

    static func spent(_ work: () -> Void) -> Double {
        let start = processorTime()
        work()
        return processorTime() - start
    }

    /// The cost of painting the view in a new host, and of being asked for the same view again.
    static func costs(_ view: AnyView) -> (first: Double, again: Double) {
        let host = UIHostingController(rootView: view)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
        window.rootViewController = host
        let first = spent {
            window.makeKeyAndVisible()
            window.layoutIfNeeded()
        }
        let again = spent {
            host.rootView = view
            window.layoutIfNeeded()
        }
        window.isHidden = true
        return (first, again)
    }

    static func main() {
        _ = costs(AnyView(Color.red))
        var failures: [String] = []
        for (width, height) in [(80.0, 80.0), (360.0, 200.0)] {
            for line in [1.0, 4.0, 24.0] {
                let style = StrokeStyle(lineWidth: line)
                func painted(_ shape: some Shape) -> AnyView {
                    AnyView(shape.stroke(Color.black, style: style).frame(width: width, height: height))
                }
                func outlined(_ shape: some Shape) -> AnyView {
                    AnyView(shape.stroke(style: style).frame(width: width, height: height))
                }
                func compare<S: Shape>(_ name: String, circular: S, continuous: S) {
                    let limit = 3 * costs(outlined(circular)).first
                    for (form, view) in [("stroke(_:style:)", painted(continuous)), ("stroke(style:)", outlined(continuous))] {
                        let cost = costs(view).first
                        if !(cost <= limit) {
                            failures.append("\(name) \(form) \(width)x\(height) line \(line): \(cost) ms, limit \(limit) ms")
                        }
                    }
                }
                compare("RoundedRectangle", circular: RoundedRectangle(cornerRadius: 24, style: .circular),
                        continuous: RoundedRectangle(cornerRadius: 24, style: .continuous))
                compare("Capsule", circular: Capsule(style: .circular), continuous: Capsule(style: .continuous))
            }
        }
        // A wide circular stroke is slow to rasterize, so that rasterizing it anew shows.
        let wide = costs(AnyView(Capsule(style: .circular).stroke(Color.black, lineWidth: 24).frame(width: 80, height: 80)))
        if !(wide.again < wide.first / 4) { failures.append("the same picture again: \(wide.again) ms after \(wide.first) ms") }
        precondition(failures.isEmpty, failures.joined(separator: "\n"))
    }
}
