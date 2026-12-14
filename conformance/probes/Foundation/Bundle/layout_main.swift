// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func suffix(_ path: String?, in base: String) -> String? {
    guard let path else { return nil }
    guard path == base || path.hasPrefix(base + "/") else { return "(outside bundle)" }
    return String(path.dropFirst(base.count))
}

func probe_Foundation_Bundle_layout_main(_ r: Recorder) {
    let bundle = Bundle.main
    let base = URL(fileURLWithPath: bundle.bundlePath, isDirectory: true)
    r.record("bundleURLMatches", bundle.bundleURL.path == bundle.bundlePath)
    r.record("bundleIsFileURL", bundle.bundleURL.isFileURL)
    r.record("resource", suffix(bundle.resourcePath, in: base.path))
    r.record("resourceURLMatches", bundle.resourceURL?.path == bundle.resourcePath)
    r.record("resourceURLPresent", bundle.resourceURL != nil)
    let launchedName = CommandLine.arguments.first.map {
        URL(fileURLWithPath: $0).lastPathComponent
    }
    r.record("executableMatchesLaunch", launchedName != nil && bundle.executableURL?.lastPathComponent == launchedName)
    r.record("executableURLMatches", bundle.executableURL?.path == bundle.executablePath)
    r.record("executableURLPresent", bundle.executableURL != nil)
    r.record("privateFrameworks", suffix(bundle.privateFrameworksPath, in: base.path))
    r.record("privateFrameworksURLMatches", bundle.privateFrameworksURL?.path == bundle.privateFrameworksPath)
    r.record("privateFrameworksURLPresent", bundle.privateFrameworksURL != nil)
    r.record("sharedFrameworks", suffix(bundle.sharedFrameworksPath, in: base.path))
    r.record("sharedFrameworksURLMatches", bundle.sharedFrameworksURL?.path == bundle.sharedFrameworksPath)
    r.record("sharedFrameworksURLPresent", bundle.sharedFrameworksURL != nil)
    r.record("sharedSupport", suffix(bundle.sharedSupportPath, in: base.path))
    r.record("sharedSupportURLMatches", bundle.sharedSupportURL?.path == bundle.sharedSupportPath)
    r.record("sharedSupportURLPresent", bundle.sharedSupportURL != nil)
    r.record("builtInPlugIns", suffix(bundle.builtInPlugInsPath, in: base.path))
    r.record("builtInPlugInsURLMatches", bundle.builtInPlugInsURL?.path == bundle.builtInPlugInsPath)
    r.record("builtInPlugInsURLPresent", bundle.builtInPlugInsURL != nil)
}
