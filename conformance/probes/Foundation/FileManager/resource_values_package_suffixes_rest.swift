// SPDX-License-Identifier: Apache-2.0
// U27: isPackage of empty directories across further candidate suffixes.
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
    func write(_ rel: String) { _ = fm.createFile(atPath: p(rel), contents: Data("x".utf8), attributes: nil) }
    func link(_ rel: String, _ dest: String) { try! fm.createSymbolicLink(atPath: p(rel), withDestinationPath: dest) }
}

private func isPackage(_ url: URL, _ keys: Set<URLResourceKey>) -> String {
    do {
        let values = try url.resourceValues(forKeys: keys)
        return values.isPackage.map { $0 ? "true" : "false" } ?? "nil"
    } catch {
        let ns = error as NSError
        return "threw " + ns.domain + " " + String(ns.code)
    }
}

func probe_Foundation_FileManager_resource_values_package_suffixes_rest(_ r: Recorder) {
    let s = Sandbox("resource_values_package_suffixes_rest")
    defer { s.cleanup() }
    let suffixes = [
        "mdtemplate", "clipping", "pictclipping", "axbundle", "xcdevice", "xctemplate", "xcsnippets", "xcsnapshots",
        "tracedb", "ktrace", "hmbundle", "ipsw", "ipcc", "loctable", "xcstoredata", "pvt",
        "livephoto", "aae", "imoviemobile", "concert", "patch", "cst", "exs", "gbproj",
        "mainstage", "moef", "motr", "compressor", "compressorsetting", "fcpxmld", "cinetemplate", "dvdmedia",
        "eyetv", "pproj", "kpf", "webbookmark", "iwb", "backupbundle", "backupdb", "sparsecatalog",
        "xip", "hdef", "itlp", "ite", "itms", "itmsp", "shazamcatalog", "mtlpackage",
        "mlmodel", "mlcomputeplan", "aimodel", "mlarchive", "realitycomposerpro", "rkassets", "xctestplan", "referenceobject",
        "icon", "pxd", "xcdistributionlogs", "xccheckout", "xcscmblueprint", "xcuserdatad", "xcschemes", "mobileconfig",
        "configprofile", "wwdc", "spl", "dtps", "swtpl", "tmbundle", "logicproj", "cstemplate",
        "fcarch", "memgraph", "xcactivitylog",
    ]
    for suffix in suffixes {
        s.mkdir("d." + suffix)
        r.record(suffix, isPackage(s.u("d." + suffix), [.isPackageKey]))
    }
}
