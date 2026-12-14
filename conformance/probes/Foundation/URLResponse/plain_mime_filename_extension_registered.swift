// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_plain_mime_filename_extension_registered(_ r: Recorder) {
    let url = URL(string: "https://example.com/a/download")!
    let types = [
        "application/epub+zip", "application/gzip", "application/java-archive", "application/ld+json",
        "application/msword", "application/octet-stream", "application/ogg", "application/pkcs7-mime",
        "application/rtf", "application/sql", "application/vnd.apple.mpegurl",
        "application/vnd.ms-excel", "application/vnd.ms-powerpoint",
        "application/vnd.oasis.opendocument.spreadsheet", "application/vnd.oasis.opendocument.text",
        "application/vnd.openxmlformats-officedocument.presentationml.presentation",
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        "application/wasm", "application/x-7z-compressed", "application/x-tar",
        "application/xhtml+xml", "application/yaml",
        "audio/aac", "audio/flac", "audio/mp4", "audio/ogg", "audio/wav", "audio/wave", "audio/x-wav",
        "font/otf", "font/ttf", "font/woff", "font/woff2",
        "image/avif", "image/bmp", "image/heic", "image/heic-sequence", "image/heif",
        "image/svg+xml", "image/tiff", "image/vnd.microsoft.icon", "image/x-icon",
        "model/gltf+json", "model/gltf-binary", "model/usdz+zip",
        "text/calendar", "text/css", "text/csv", "text/javascript", "text/markdown",
        "text/tab-separated-values", "text/vcard", "text/xml",
        "video/mpeg", "video/ogg", "video/quicktime", "video/webm",
    ]
    for type in types {
        let response = URLResponse(url: url, mimeType: type, expectedContentLength: -1, textEncodingName: nil)
        r.record(type, response.suggestedFilename)
    }
}
