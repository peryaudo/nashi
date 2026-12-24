// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

private struct Failure: Error { let code: Int }

func probe_SwiftUI_Animations_closure_results(_ r: Recorder) {
    r.record("transaction", withTransaction(Transaction(animation: .linear)) { 7 })
    r.record("keyPath", withTransaction(\.disablesAnimations, true) { "text" })
    r.record("keyPathAnimation", withTransaction(\.animation, Animation.linear) { 2.5 })
    r.record("animation", withAnimation(.linear) { [1, 2] })
    r.record("animationNil", withAnimation(nil) { true })
    do { try withTransaction(Transaction()) { throw Failure(code: 1) } }
    catch { r.record("transactionThrew", (error as? Failure)?.code) }
    do { try withTransaction(\.disablesAnimations, true) { throw Failure(code: 2) } }
    catch { r.record("keyPathThrew", (error as? Failure)?.code) }
    do { try withAnimation { throw Failure(code: 3) } }
    catch { r.record("animationThrew", (error as? Failure)?.code) }
}
