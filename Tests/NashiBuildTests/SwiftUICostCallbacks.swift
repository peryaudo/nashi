// SPDX-License-Identifier: Apache-2.0

import Glibc
import SwiftUI

private func mark(_ event: String) {
    let line = "Cost callback \(event)\n"
    _ = line.withCString { write(STDERR_FILENO, $0, strlen($0)) }
}

private func processorNanoseconds() -> Int64 {
    var time = timespec()
    precondition(clock_gettime(CLOCK_THREAD_CPUTIME_ID, &time) == 0)
    return Int64(time.tv_sec) * 1_000_000_000 + Int64(time.tv_nsec)
}

private func callbackWork(_ callback: String) {
    let start = processorNanoseconds()
    var elapsed: Int64
    repeat {
        elapsed = processorNanoseconds() - start
    } while elapsed < 10_000_000
    mark("\(callback) \(elapsed)")
}

private struct MeasuredModifier: ViewModifier {
    func body(content: Content) -> some View {
        let _ = callbackWork("modifier body")
        ZStack { content }
    }
}

@main
struct CostCallbacks: App {
    var body: some Scene {
        let _ = mark("app body")
        WindowGroup {
            Canvas { context, _ in
                mark("renderer")
                if CommandLine.arguments.contains("--clip") {
                    context.clipToLayer { _ in callbackWork("layer") }
                } else {
                    context.drawLayer { _ in callbackWork("layer") }
                }
            }
            .frame(width: 24, height: 24)
            .modifier(MeasuredModifier())
        }
    }
}
