// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_code_values_12(_ r: Recorder) {
    r.record("cannotDecodeRawData", [URLError.Code.cannotDecodeRawData.rawValue, URLError.cannotDecodeRawData.rawValue, NSURLErrorCannotDecodeRawData])
    r.record("cannotFindHost", [URLError.Code.cannotFindHost.rawValue, URLError.cannotFindHost.rawValue, NSURLErrorCannotFindHost])
    r.record("cannotLoadFromNetwork", [URLError.Code.cannotLoadFromNetwork.rawValue, URLError.cannotLoadFromNetwork.rawValue, NSURLErrorCannotLoadFromNetwork])
    r.record("cannotMoveFile", [URLError.Code.cannotMoveFile.rawValue, URLError.cannotMoveFile.rawValue, NSURLErrorCannotMoveFile])
    r.record("cannotOpenFile", [URLError.Code.cannotOpenFile.rawValue, URLError.cannotOpenFile.rawValue, NSURLErrorCannotOpenFile])
    r.record("cannotParseResponse", [URLError.Code.cannotParseResponse.rawValue, URLError.cannotParseResponse.rawValue, NSURLErrorCannotParseResponse])
    r.record("cannotRemoveFile", [URLError.Code.cannotRemoveFile.rawValue, URLError.cannotRemoveFile.rawValue, NSURLErrorCannotRemoveFile])
    r.record("cannotWriteToFile", [URLError.Code.cannotWriteToFile.rawValue, URLError.cannotWriteToFile.rawValue, NSURLErrorCannotWriteToFile])
    r.record("clientCertificateRejected", [URLError.Code.clientCertificateRejected.rawValue, URLError.clientCertificateRejected.rawValue, NSURLErrorClientCertificateRejected])
    r.record("clientCertificateRequired", [URLError.Code.clientCertificateRequired.rawValue, URLError.clientCertificateRequired.rawValue, NSURLErrorClientCertificateRequired])
    r.record("dataLengthExceedsMaximum", [URLError.Code.dataLengthExceedsMaximum.rawValue, URLError.dataLengthExceedsMaximum.rawValue, NSURLErrorDataLengthExceedsMaximum])
    r.record("dataNotAllowed", [URLError.Code.dataNotAllowed.rawValue, URLError.dataNotAllowed.rawValue, NSURLErrorDataNotAllowed])
}
