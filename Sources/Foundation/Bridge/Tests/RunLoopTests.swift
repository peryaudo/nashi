// SPDX-License-Identifier: Apache-2.0

// Tests of RunLoop and Timer on the Nashi target (Sources/Foundation/RunLoop) beside the probes
// of Foundation/RunLoop, which judge everything a probe can observe: what needs a second thread,
// a comparison with the clock, or a process that ends. They lie in this target because it is
// the one of Foundation that the package holds; they share its one build of the modules
// (FrameworkBuild.swift).

import Foundation
import XCTest

private let loopPrograms = repository.appendingPathComponent("Sources/Foundation/RunLoop/Tests/Programs")

final class RunLoopTests: XCTestCase {
    /// The loops of two threads, waking a loop from another thread, the schedule of a repeating
    /// timer, messages scheduled during a run, the limit date inside a timer's block, times that
    /// are no number, descriptions, and main-queue Dispatch work.
    func testLoopsOfThreadsSchedulesOddTimesAndDescriptions() throws {
        try expectChecks(48, of: try FrameworkBuild.made().program("Loops", in: loopPrograms))
    }

    /// `getCFRunLoop()` is declared and unimplemented.
    func testTheCoreFoundationLoopIsUnimplemented() throws {
        try expectUnimplemented("RunLoop.getCFRunLoop()", of: try FrameworkBuild.made().program("Loops", in: loopPrograms), reaching: "cf-run-loop")
    }

    /// A block queued for no mode ends the process in the call, as the precondition of the spec
    /// memo says ("Ended the process", B5), and is not an unimplemented member.
    func testABlockForNoModeEndsTheProcess() throws {
        let ended = try executeProgram([try FrameworkBuild.made().program("Loops", in: loopPrograms).path, "empty-modes"])
        XCTAssertTrue(ended.signalled, "status \(ended.status)")
        XCTAssertEqual(ended.output, "")
        XCTAssertTrue(ended.errors.contains("RunLoop.perform(inModes:block:): the modes of a block must have at least one element"), ended.errors)
        XCTAssertFalse(ended.errors.contains("unimplemented API"), ended.errors)
    }

    /// The declarations have the types the documentation states, the mode type is the one name
    /// `RunLoop.Mode`, and no Swift source can make an invocation.
    func testDeclarationsHaveTheDocumentedSwiftTypes() throws {
        let frameworks = try FrameworkBuild.made()
        let accepted = try frameworks.typeCheck("""
            import Foundation
            final class Target: NSObject { @objc func take(_ argument: Any?) {} }
            let mode: RunLoop.Mode = .default
            let modes: Set<RunLoop.Mode> = [.common, RunLoop.Mode("a"), RunLoop.Mode(rawValue: "a")]
            let raw: String = mode.rawValue
            let loop: RunLoop = .current
            let limit: Date? = loop.limitDate(forMode: mode)
            let ran: Bool = loop.run(mode: mode, before: Date())
            let current: RunLoop.Mode? = loop.currentMode
            let timer: Timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { (_: Timer) in }
            let other = Timer(fireAt: Date(), interval: 1, target: Target(), selector: #selector(Target.take(_:)), userInfo: nil, repeats: true)
            let info: Any? = other.userInfo
            let numbers: (TimeInterval, TimeInterval, Date, Bool) = (timer.timeInterval, timer.tolerance, timer.fireDate, timer.isValid)
            loop.add(Port(), forMode: mode)
            loop.perform(#selector(Target.take(_:)), target: Target(), argument: nil, order: 0, modes: [mode])
            let reference: (RunLoop) -> () -> CFRunLoop = RunLoop.getCFRunLoop
            let invoked = Timer.init(timeInterval:invocation:repeats:)
            let objects: [NSObject] = [loop, timer, Port(), Timer(), RunLoop()]
            let text: String = String(format: "%@ %d", loop, 3) + String(format: "%@", arguments: [timer])
            _ = (modes, raw, limit, ran, current, info, numbers, reference, invoked, objects, text)

            """, name: "run-loop-accepted")
        XCTAssertEqual(accepted.status, 0, accepted.everything)
        for (name, line, message) in [("invocation", "_ = NSInvocation()", "unavailable"),
                                      ("fire-date-block", "_ = Timer(fireDate: Date(), interval: 1, repeats: false) { _ in }", "error:"),
                                      ("mode-string", "let mode: RunLoop.Mode = \"a\"", "error:"),
                                      ("mode-objective-c-name", "let mode: NSRunLoopMode = .default", "cannot find type 'NSRunLoopMode' in scope")] {
            let ended = try frameworks.typeCheck("import Foundation\n\(line)\n", name: "run-loop-refused-\(name)")
            XCTAssertEqual(ended.status, 1, "\(line)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains(message), "\(line)\n\(ended.errors)")
        }
    }
}
