// SPDX-License-Identifier: Apache-2.0
// P3: arguments equals CommandLine.arguments.
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_p3_arguments_equal_commandline(_ r: Recorder) {
    r.record("equal", ProcessInfo.processInfo.arguments == CommandLine.arguments)
}
