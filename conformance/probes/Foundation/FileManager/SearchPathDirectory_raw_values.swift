// SPDX-License-Identifier: Apache-2.0
// U46: the documented iOS raw-value mapping.
import Foundation
import ProbeKit

func probe_Foundation_FileManager_SearchPathDirectory_raw_values(_ r: Recorder) {
    if #available(iOS 11.0, *) {
        let values: [(String, FileManager.SearchPathDirectory)] = [
            ("applicationDirectory", .applicationDirectory),
            ("demoApplicationDirectory", .demoApplicationDirectory),
            ("developerApplicationDirectory", .developerApplicationDirectory),
            ("adminApplicationDirectory", .adminApplicationDirectory),
            ("libraryDirectory", .libraryDirectory),
            ("developerDirectory", .developerDirectory),
            ("userDirectory", .userDirectory),
            ("documentationDirectory", .documentationDirectory),
            ("documentDirectory", .documentDirectory),
            ("coreServiceDirectory", .coreServiceDirectory),
            ("autosavedInformationDirectory", .autosavedInformationDirectory),
            ("desktopDirectory", .desktopDirectory),
            ("cachesDirectory", .cachesDirectory),
            ("applicationSupportDirectory", .applicationSupportDirectory),
            ("downloadsDirectory", .downloadsDirectory),
            ("inputMethodsDirectory", .inputMethodsDirectory),
            ("moviesDirectory", .moviesDirectory),
            ("musicDirectory", .musicDirectory),
            ("picturesDirectory", .picturesDirectory),
            ("printerDescriptionDirectory", .printerDescriptionDirectory),
            ("sharedPublicDirectory", .sharedPublicDirectory),
            ("preferencePanesDirectory", .preferencePanesDirectory),
            ("itemReplacementDirectory", .itemReplacementDirectory),
            ("allApplicationsDirectory", .allApplicationsDirectory),
            ("allLibrariesDirectory", .allLibrariesDirectory),
            ("trashDirectory", .trashDirectory),
        ]
        for (name, value) in values {
            r.record(name, value.rawValue)
        }

        let maxRawValue = values.map { pair in pair.1.rawValue }.max()!
        let lowRawValue: UInt = 0
        r.record("lowInputResult", FileManager.SearchPathDirectory(rawValue: lowRawValue)?.rawValue)
        r.record("aboveMaximumResult", FileManager.SearchPathDirectory(rawValue: maxRawValue + 1)?.rawValue)
    }
}
