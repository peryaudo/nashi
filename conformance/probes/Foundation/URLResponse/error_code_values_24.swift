// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_code_values_24(_ r: Recorder) {
    r.record("dnsLookupFailed", [URLError.Code.dnsLookupFailed.rawValue, URLError.dnsLookupFailed.rawValue, NSURLErrorDNSLookupFailed])
    r.record("downloadDecodingFailedMidStream", [URLError.Code.downloadDecodingFailedMidStream.rawValue, URLError.downloadDecodingFailedMidStream.rawValue, NSURLErrorDownloadDecodingFailedMidStream])
    r.record("downloadDecodingFailedToComplete", [URLError.Code.downloadDecodingFailedToComplete.rawValue, URLError.downloadDecodingFailedToComplete.rawValue, NSURLErrorDownloadDecodingFailedToComplete])
    r.record("fileDoesNotExist", [URLError.Code.fileDoesNotExist.rawValue, URLError.fileDoesNotExist.rawValue, NSURLErrorFileDoesNotExist])
    r.record("fileIsDirectory", [URLError.Code.fileIsDirectory.rawValue, URLError.fileIsDirectory.rawValue, NSURLErrorFileIsDirectory])
    r.record("httpTooManyRedirects", [URLError.Code.httpTooManyRedirects.rawValue, URLError.httpTooManyRedirects.rawValue, NSURLErrorHTTPTooManyRedirects])
    r.record("internationalRoamingOff", [URLError.Code.internationalRoamingOff.rawValue, URLError.internationalRoamingOff.rawValue, NSURLErrorInternationalRoamingOff])
    r.record("networkConnectionLost", [URLError.Code.networkConnectionLost.rawValue, URLError.networkConnectionLost.rawValue, NSURLErrorNetworkConnectionLost])
    r.record("noPermissionsToReadFile", [URLError.Code.noPermissionsToReadFile.rawValue, URLError.noPermissionsToReadFile.rawValue, NSURLErrorNoPermissionsToReadFile])
    r.record("notConnectedToInternet", [URLError.Code.notConnectedToInternet.rawValue, URLError.notConnectedToInternet.rawValue, NSURLErrorNotConnectedToInternet])
    r.record("redirectToNonExistentLocation", [URLError.Code.redirectToNonExistentLocation.rawValue, URLError.redirectToNonExistentLocation.rawValue, NSURLErrorRedirectToNonExistentLocation])
    r.record("requestBodyStreamExhausted", [URLError.Code.requestBodyStreamExhausted.rawValue, URLError.requestBodyStreamExhausted.rawValue, NSURLErrorRequestBodyStreamExhausted])
}
