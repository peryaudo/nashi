// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_FontRegistration_error_raw_values(_ r: Recorder) {
    r.record("fileNotFound", CTFontManagerError.fileNotFound.rawValue)
    r.record("insufficientPermissions", CTFontManagerError.insufficientPermissions.rawValue)
    r.record("unrecognizedFormat", CTFontManagerError.unrecognizedFormat.rawValue)
    r.record("invalidFontData", CTFontManagerError.invalidFontData.rawValue)
    r.record("alreadyRegistered", CTFontManagerError.alreadyRegistered.rawValue)
    r.record("exceededResourceLimit", CTFontManagerError.exceededResourceLimit.rawValue)
    r.record("assetNotFound", CTFontManagerError.assetNotFound.rawValue)
    r.record("notRegistered", CTFontManagerError.notRegistered.rawValue)
    r.record("inUse", CTFontManagerError.inUse.rawValue)
    r.record("systemRequired", CTFontManagerError.systemRequired.rawValue)
    r.record("registrationFailed", CTFontManagerError.registrationFailed.rawValue)
    r.record("missingEntitlement", CTFontManagerError.missingEntitlement.rawValue)
    r.record("insufficientInfo", CTFontManagerError.insufficientInfo.rawValue)
    r.record("cancelledByUser", CTFontManagerError.cancelledByUser.rawValue)
    r.record("duplicatedName", CTFontManagerError.duplicatedName.rawValue)
    r.record("invalidFilePath", CTFontManagerError.invalidFilePath.rawValue)
    r.record("unsupportedScope", CTFontManagerError.unsupportedScope.rawValue)
}
