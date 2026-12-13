// SPDX-License-Identifier: Apache-2.0
// isPackage of empty directories across candidate suffixes no other package probe samples.
import Foundation
import ProbeKit

nonisolated(unsafe) private let fm = FileManager.default

private struct Sandbox {
    let base: String
    init(_ name: String) {
        base = fm.temporaryDirectory.path + "/nashi_FM_" + name
        try? fm.removeItem(atPath: base)
        try! fm.createDirectory(atPath: base, withIntermediateDirectories: true, attributes: nil)
    }
    func cleanup() { try? fm.removeItem(atPath: base) }
    func p(_ rel: String) -> String { base + "/" + rel }
    func u(_ rel: String) -> URL { URL(fileURLWithPath: base + "/" + rel) }
    func mkdir(_ rel: String) { try! fm.createDirectory(atPath: p(rel), withIntermediateDirectories: true, attributes: nil) }
    func link(_ rel: String, _ dest: String) { try! fm.createSymbolicLink(atPath: p(rel), withDestinationPath: dest) }
}

private func isPackage(_ url: URL) -> String {
    do {
        let values = try url.resourceValues(forKeys: [.isPackageKey])
        return values.isPackage.map { $0 ? "true" : "false" } ?? "nil"
    } catch {
        return "threw"
    }
}

func probe_Foundation_FileManager_resource_values_package_suffixes_other(_ r: Recorder) {
    let s = Sandbox("resource_values_package_suffixes_other")
    defer { s.cleanup() }
    let suffixes = [
        "xcmappingmodel", "mlpackage", "mlproj", "docc", "doccarchive", "caar", "xctoolchain",
        "toolchain", "sdk", "platform", "xcstickers", "instrpkg", "instrdst", "help", "ofx",
        "webplugin", "qtcomponent", "ideplugin", "dvtplugin", "ibplugin", "pbplugin", "caction",
        "localized", "noindex", "migratedaplibrary", "migratedphotolibrary", "fcpcache", "motn", "moti",
        "lrlibrary", "lrdata", "mindnode", "ooutline", "gstencil", "gtemplate", "kth", "nmbtemplate",
        "pmdoc", "dist", "mbox", "abcdp", "mailplugin", "addressbookplugin", "screenflow", "utm",
        "arproject", "intentdefinition", "xcstrings", "scriptsuite", "bridgesupport", "xcsettings",
        "fs", "profile", "keychain", "sks", "atlasc", "lsr", "imagestack", "brandassets", "colorset",
        "dataset", "symbolset", "stickerpack", "vmbundle", "shoebox", "aar", "jar", "war", "crash",
        "dext", "sysext", "networkextension", "logarchive", "spindump", "cdoc", "fileloc", "inetloc",
        "xcodeplugin", "vstpreset", "clr", "ichatstyle", "adiumplugin", "sparseimagebundle", "sbsar",
    ]
    for suffix in suffixes {
        s.mkdir("d." + suffix)
        r.record(suffix, isPackage(s.u("d." + suffix)))
    }
}
