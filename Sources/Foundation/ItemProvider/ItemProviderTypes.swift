// SPDX-License-Identifier: Apache-2.0

internal import NashiRuntime

internal struct ItemProviderTransfer<Value>: @unchecked Sendable {
    let value: Value
}

internal enum ItemProviderTypes {
    private struct Declaration {
        let identifier: String
        let parents: [String]
        let filenameExtensions: [String]
        let mimeTypes: [String]

        init(_ identifier: String, parents: [String] = [], extensions: [String] = [], mimeTypes: [String] = []) {
            self.identifier = identifier
            self.parents = parents
            self.filenameExtensions = extensions
            self.mimeTypes = mimeTypes
        }
    }

    // Foundation/NSItemProvider.md, “Type declarations and registry coverage”.
    private static let declarations: [Declaration] = [
        Declaration("public.item"),
        Declaration("public.content"),
        Declaration("public.composite-content", parents: ["public.content"]),
        Declaration("public.data", parents: ["public.item"]),
        Declaration("public.database"),
        Declaration("public.calendar-event"),
        Declaration("public.message"),
        Declaration("public.presentation", parents: ["public.composite-content"]),
        Declaration("public.contact"),
        Declaration("public.archive"),
        Declaration("public.disk-image", parents: ["public.archive"]),
        Declaration("public.text", parents: ["public.content", "public.data"]),
        Declaration("public.plain-text", parents: ["public.text"], extensions: ["txt"], mimeTypes: ["text/plain"]),
        Declaration("public.utf8-plain-text", parents: ["public.plain-text"]),
        Declaration("public.utf16-external-plain-text", parents: ["public.plain-text"]),
        Declaration("public.utf16-plain-text", parents: ["public.plain-text"]),
        Declaration("com.apple.traditional-mac-plain-text", parents: ["public.plain-text"]),
        Declaration("public.rtf", parents: ["public.text"], extensions: ["rtf"], mimeTypes: ["text/rtf"]),
        Declaration("com.apple.ink.inktext", parents: ["public.data"]),
        Declaration("public.html", parents: ["public.text"], extensions: ["html", "htm"], mimeTypes: ["text/html"]),
        Declaration("public.xml", parents: ["public.text"], extensions: ["xml"], mimeTypes: ["text/xml"]),
        Declaration("public.source-code", parents: ["public.plain-text"]),
        Declaration("public.c-source", parents: ["public.source-code"], extensions: ["c"]),
        Declaration("public.objective-c-source", parents: ["public.source-code"], extensions: ["m"]),
        Declaration("public.c-plus-plus-source", parents: ["public.source-code"],
                    extensions: ["cp", "cpp", "c++", "cc", "cxx"]),
        Declaration("public.objective-c-plus-plus-source", parents: ["public.source-code"], extensions: ["mm"]),
        Declaration("public.c-header", parents: ["public.source-code"], extensions: ["h"]),
        Declaration("public.c-plus-plus-header", parents: ["public.source-code"], extensions: ["hpp", "h++", "hxx"]),
        Declaration("com.sun.java-source", parents: ["public.source-code"], extensions: ["java", "jav"]),
        Declaration("public.script", parents: ["public.source-code"]),
        Declaration("public.assembly-source", parents: ["public.source-code"], extensions: ["s"]),
        Declaration("com.apple.rez-source", parents: ["public.source-code"], extensions: ["r"]),
        Declaration("public.mig-source", parents: ["public.source-code"], extensions: ["defs", "mig"]),
        Declaration("com.apple.symbol-export", parents: ["public.source-code"], extensions: ["exp"]),
        Declaration("com.netscape.javascript-source", parents: ["public.source-code", "public.executable"], extensions: ["js", "jscript", "javascript"],
                    mimeTypes: ["text/javascript"]),
        Declaration("public.shell-script", parents: ["public.script"], extensions: ["sh", "command"]),
        Declaration("public.csh-script", parents: ["public.shell-script"], extensions: ["csh"]),
        Declaration("public.perl-script", parents: ["public.shell-script"], extensions: ["pl", "pm"],
                    mimeTypes: ["text/x-perl-script"]),
        Declaration("public.python-script", parents: ["public.shell-script"], extensions: ["py"],
                    mimeTypes: ["text/x-python-script"]),
        Declaration("public.ruby-script", parents: ["public.shell-script"], extensions: ["rb", "rbw"],
                    mimeTypes: ["text/ruby-script"]),
        Declaration("public.php-script", parents: ["public.shell-script"], extensions: ["php", "php3", "php4", "ph3", "ph4", "phtml"],
                    mimeTypes: ["text/x-php-script", "text/php", "application/php"]),
        Declaration("com.sun.java-web-start", parents: ["public.xml"], extensions: ["jnlp"],
                    mimeTypes: ["application/x-java", "application/jnlp"]),
        Declaration("com.apple.applescript.text", parents: ["public.script"], extensions: ["applescript"]),
        Declaration("com.apple.applescript.script", parents: ["public.data"], extensions: ["scpt"]),
        Declaration("public.object-code", parents: ["public.data", "public.executable"], extensions: ["o"]),
        Declaration("com.apple.mach-o-binary", parents: ["public.data", "public.executable"]),
        Declaration("com.apple.pef-binary", parents: ["public.data", "public.executable"]),
        Declaration("com.microsoft.windows-executable", parents: ["public.data", "public.executable"], extensions: ["exe"],
                    mimeTypes: ["application/x-msdownload"]),
        Declaration("com.microsoft.windows-dynamic-link-library", parents: ["public.data", "public.executable"], extensions: ["dll"],
                    mimeTypes: ["application/x-msdownload"]),
        Declaration("com.sun.java-class", parents: ["public.data", "public.executable"], extensions: ["class"]),
        Declaration("com.sun.java-archive", parents: ["public.data", "public.executable", "public.archive"], extensions: ["jar"],
                    mimeTypes: ["application/java-archive"]),
        Declaration("com.apple.quartz-composer-composition", parents: ["public.data", "public.executable"], extensions: ["qtz"],
                    mimeTypes: ["application/x-quartzcomposer"]),
        Declaration("org.gnu.gnu-tar-archive", parents: ["public.data", "public.archive"], extensions: ["gtar"],
                    mimeTypes: ["application/x-gtar"]),
        Declaration("public.tar-archive", parents: ["org.gnu.gnu-tar-archive"], extensions: ["tar"],
                    mimeTypes: ["application/x-tar", "application/tar"]),
        Declaration("org.gnu.gnu-zip-archive", parents: ["public.data", "public.archive"], extensions: ["gz", "gzip"],
                    mimeTypes: ["application/x-gzip", "application/gzip"]),
        Declaration("org.gnu.gnu-zip-tar-archive", parents: ["org.gnu.gnu-zip-archive"], extensions: ["tgz"]),
        Declaration("com.apple.binhex-archive", parents: ["public.data", "public.archive"], extensions: ["hqx"],
                    mimeTypes: ["application/mac-binhex40", "application/mac-binhex", "application/binhex"]),
        Declaration("com.apple.macbinary-archive", parents: ["public.data", "public.archive"], extensions: ["bin"],
                    mimeTypes: ["application/x-macbinary", "application/macbinary"]),
        Declaration("public.url", parents: ["public.data"]),
        Declaration("public.file-url", parents: ["public.url"]),
        Declaration("public.url-name"),
        Declaration("public.vcard", parents: ["public.data", "public.content"], extensions: ["vcf", "vcard"],
                    mimeTypes: ["text/directory", "text/vcard", "text/x-vcard"]),
        Declaration("public.image", parents: ["public.data", "public.content"]),
        Declaration("public.fax", parents: ["public.image"]),
        Declaration("public.jpeg", parents: ["public.image"], extensions: ["jpg", "jpeg"], mimeTypes: ["image/jpeg"]),
        Declaration("public.jpeg-2000", parents: ["public.image"], extensions: ["jp2"], mimeTypes: ["image/jp2"]),
        Declaration("public.tiff", parents: ["public.image"], extensions: ["tif", "tiff"], mimeTypes: ["image/tiff"]),
        Declaration("public.camera-raw-image", parents: ["public.image"]),
        Declaration("com.apple.pict", parents: ["public.image"], extensions: ["pic", "pct", "pict"],
                    mimeTypes: ["image/pict", "image/x-pict", "image/x-macpict"]),
        Declaration("com.apple.macpaint-image", parents: ["public.image"], extensions: ["pntg"]),
        Declaration("public.png", parents: ["public.image"], extensions: ["png"], mimeTypes: ["image/png"]),
        Declaration("public.xbitmap-image", parents: ["public.image"], extensions: ["xbm"],
                    mimeTypes: ["image/x-quicktime"]),
        Declaration("com.apple.quicktime-image", parents: ["public.image"], extensions: ["qif", "qtif"],
                    mimeTypes: ["image/x-quicktime"]),
        Declaration("com.apple.icns", parents: ["public.image"], extensions: ["icns"]),
        Declaration("com.apple.txn.text-multimedia-data", parents: ["public.data", "public.composite-content"]),
        Declaration("public.audiovisual-content", parents: ["public.data", "public.content"]),
        Declaration("public.movie", parents: ["public.audiovisual-content"]),
        Declaration("public.video", parents: ["public.movie"]),
        Declaration("com.apple.quicktime-movie", parents: ["public.movie"], extensions: ["mov", "qt"],
                    mimeTypes: ["video/quicktime"]),
        Declaration("public.avi", parents: ["public.movie"], extensions: ["avi", "vfw"],
                    mimeTypes: ["video/avi", "video/msvideo", "video/x-msvideo"]),
        Declaration("public.mpeg", parents: ["public.movie"], extensions: ["mpg", "mpeg", "m75", "m15"],
                    mimeTypes: ["video/mpg", "video/mpeg", "video/x-mpg", "video/x-mpeg"]),
        Declaration("public.mpeg-4", parents: ["public.movie"], extensions: ["mp4"],
                    mimeTypes: ["video/mp4", "video/mp4v"]),
        Declaration("public.3gpp", parents: ["public.movie"], extensions: ["3gp", "3gpp"],
                    mimeTypes: ["video/3gpp", "audio/3gpp"]),
        Declaration("public.3gpp2", parents: ["public.movie"], extensions: ["3g2", "3gp2"],
                    mimeTypes: ["video/3gpp2", "audio/3gpp2"]),
        Declaration("public.audio", parents: ["public.audiovisual-content"]),
        Declaration("public.mp3", parents: ["public.audio"], extensions: ["mp3"],
                    mimeTypes: ["audio/mpeg", "audio/mpeg3", "audio/mpg", "audio/mp3", "audio/x-mpeg", "audio/x-mpeg3", "audio/x-mpg", "audio/x-mp3"]),
        Declaration("public.mpeg-4-audio", parents: ["public.audio", "public.mpeg4"], extensions: ["m4a"]),
        Declaration("com.apple.protected-mpeg-4-audio", parents: ["public.audio"], extensions: ["m4p", "m4b"]),
        Declaration("public.ulaw-audio", parents: ["public.audio"], extensions: ["au", "ulw", "snd"],
                    mimeTypes: ["audio/basic", "audio/au", "audio/snd"]),
        Declaration("public.aifc-audio", parents: ["public.audio"], extensions: ["aifc", "aiff", "aif"],
                    mimeTypes: ["audio/aiff", "audio/x-aiff"]),
        Declaration("public.aiff-audio", parents: ["public.audio"], extensions: ["aiff", "aif"],
                    mimeTypes: ["audio/aiff", "audio/x-aiff"]),
        Declaration("com.apple.coreaudio-format", parents: ["public.audio"], extensions: ["caf"]),
        Declaration("public.directory", parents: ["public.item"]),
        Declaration("public.folder", parents: ["public.directory"]),
        Declaration("public.volume", parents: ["public.folder"]),
        Declaration("com.apple.package", parents: ["public.directory"]),
        Declaration("com.apple.bundle", parents: ["public.directory"], extensions: ["bundle"]),
        Declaration("public.executable"),
        Declaration("com.apple.application", parents: ["public.executable"]),
        Declaration("com.apple.application-bundle", parents: ["com.apple.package", "com.apple.bundle", "com.apple.application"],
                    extensions: ["app"]),
        Declaration("com.apple.application-file", parents: ["com.apple.application", "public.data"]),
        Declaration("com.apple.deprecated-application-file", parents: ["com.apple.application-file"]),
        Declaration("com.apple.plugin", parents: ["com.apple.bundle", "com.apple.package"], extensions: ["plugin"]),
        Declaration("com.apple.metadata-importer", parents: ["com.apple.plugin"], extensions: ["mdimporter"]),
        Declaration("com.apple.dashboard-widget", parents: ["com.apple.bundle", "com.apple.package"],
                    extensions: ["wdgt"]),
        Declaration("public.cpio-archive", parents: ["public.data"], extensions: ["cpio"]),
        Declaration("com.pkware.zip-archive", parents: ["public.data", "public.archive"],
                    mimeTypes: ["application/zip"]),
        Declaration("com.apple.webarchive", parents: ["public.data", "public.composite-content"]),
        Declaration("com.apple.framework", parents: ["com.apple.bundle"], extensions: ["framework"]),
        Declaration("com.apple.rtfd", parents: ["com.apple.package", "public.composite-content"], extensions: ["rtfd"]),
        Declaration("com.apple.flat-rtfd", parents: ["public.data", "public.composite-content"]),
        Declaration("com.apple.resolvable"),
        Declaration("public.symlink", parents: ["public.item", "com.apple.resolvable"]),
        Declaration("com.apple.mount-point", parents: ["public.item", "com.apple.resolvable"]),
        Declaration("com.apple.alias-record", parents: ["public.data", "com.apple.resolvable"]),
        Declaration("com.apple.alias-file", parents: ["public.data", "com.apple.resolvable"]),
        Declaration("public.font", parents: ["public.data"]),
        Declaration("public.truetype-font", parents: ["public.font"]),
        Declaration("com.adobe.postscript-font", parents: ["public.font"]),
        Declaration("com.apple.truetype-datafork-suitcase-font", parents: ["public.truetype-font"],
                    extensions: ["dfont"]),
        Declaration("public.opentype-font", parents: ["public.font"], extensions: ["otf"]),
        Declaration("public.truetype-ttf-font", parents: ["public.truetype-font"], extensions: ["ttf"]),
        Declaration("public.truetype-collection-font", parents: ["public.font"], extensions: ["ttc"]),
        Declaration("com.apple.font-suitcase", parents: ["public.font"], extensions: ["suit"]),
        Declaration("com.adobe.postscript-lwfn-font", parents: ["com.adobe.postscript-font"]),
        Declaration("com.adobe.postscript-pfb-font", parents: ["com.adobe.postscript-font"], extensions: ["pfb"]),
        Declaration("com.adobe.postscript.pfa-font", parents: ["com.adobe.postscript-font"], extensions: ["pfa"]),
        Declaration("com.apple.colorsync-profile", parents: ["public.data"], extensions: ["icc", "icm", "pf"]),
        Declaration("public.filename-extension", parents: ["public.case-insensitive-text"]),
        Declaration("public.mime-type", parents: ["public.case-insensitive-text"]),
        Declaration("com.apple.ostype", parents: ["public.text"]),
        Declaration("com.apple.nspboard-type", parents: ["public.text"]),
        Declaration("com.adobe.pdf", parents: ["public.data", "public.composite-content"], extensions: ["pdf"],
                    mimeTypes: ["application/pdf"]),
        Declaration("com.adobe.postscript", parents: ["public.data"], extensions: ["ps"],
                    mimeTypes: ["application/postscript"]),
        Declaration("com.adobe.encapsulated-postscript", parents: ["com.adobe.postscript"], extensions: ["eps"]),
        Declaration("com.adobe.photoshop-image", parents: ["public.image"], extensions: ["psd"],
                    mimeTypes: ["image/x-photoshop", "image/photoshop", "image/psd", "application/photoshop"]),
        Declaration("com.adobe.illustrator.ai-image", parents: ["public.image"], extensions: ["ai"]),
        Declaration("com.compuserve.gif", parents: ["public.image"], extensions: ["gif"], mimeTypes: ["image/gif"]),
        Declaration("com.microsoft.bmp", parents: ["public.image"], extensions: ["bmp"]),
        Declaration("com.microsoft.ico", parents: ["public.image"], extensions: ["ico"]),
        Declaration("com.microsoft.word.doc", parents: ["public.data"], extensions: ["doc"],
                    mimeTypes: ["application/msword"]),
        Declaration("com.microsoft.excel.xls", parents: ["public.data"], extensions: ["xls"],
                    mimeTypes: ["application/vnd.ms-excel"]),
        Declaration("com.microsoft.powerpoint.ppt", parents: ["public.data", "public.presentation"], extensions: ["ppt"],
                    mimeTypes: ["application/mspowerpoint"]),
        Declaration("com.microsoft.waveform-audio", parents: ["public.audio"], extensions: ["wav", "wave"],
                    mimeTypes: ["audio/wav", "audio/wave"]),
        Declaration("com.microsoft.advanced-systems-format", parents: ["public.audiovisual-content"], extensions: ["asf"],
                    mimeTypes: ["video/x-ms-asf"]),
        Declaration("com.microsoft.windows-media-wm", parents: ["public.movie", "com.microsoft.advanced-systems-format"], extensions: ["wm"],
                    mimeTypes: ["video/x-ms-wm"]),
        Declaration("com.microsoft.windows-media-wmv", parents: ["public.movie", "com.microsoft.advanced-systems-format"], extensions: ["wmv"],
                    mimeTypes: ["video/x-ms-wmv"]),
        Declaration("com.microsoft.windows-media-wmp", parents: ["public.movie", "com.microsoft.advanced-systems-format"], extensions: ["wmp"],
                    mimeTypes: ["video/x-ms-wmp"]),
        Declaration("com.microsoft.windows-media-wma", parents: ["public.audio", "com.microsoft.advanced-systems-format"], extensions: ["wma"],
                    mimeTypes: ["video/x-ms-wma"]),
        Declaration("com.microsoft.advanced-stream-redirector", parents: ["public.xml", "public.audiovisual-content"], extensions: ["asx"],
                    mimeTypes: ["video/x-ms-asx"]),
        Declaration("com.microsoft.windows-media-wmx", parents: ["public.audio", "com.microsoft.advanced-stream-redirector"], extensions: ["wmx"],
                    mimeTypes: ["video-x-ms-wmx"]),
        Declaration("com.microsoft.windows-media-wvx", parents: ["public.audio", "com.microsoft.advanced-stream-redirector"], extensions: ["wvx"],
                    mimeTypes: ["video-x-ms-wvx"]),
        Declaration("com.microsoft.windows-media-wax", parents: ["public.audio", "com.microsoft.advanced-stream-redirector"], extensions: ["wax"],
                    mimeTypes: ["video-x-ms-wax"]),
        Declaration("com.apple.keynote.key", parents: ["com.apple.package", "public.presentation"],
                    extensions: ["key"]),
        Declaration("com.apple.keynote.kth", parents: ["com.apple.package", "public.composite-content"],
                    extensions: ["kth"]),
        Declaration("com.truevision.tga-image", parents: ["public.image"], extensions: ["tga"],
                    mimeTypes: ["image/targa", "image/tga", "application/tga"]),
        Declaration("com.sgi.sgi-image", parents: ["public.image"], extensions: ["sgi"], mimeTypes: ["image/sgi"]),
        Declaration("com.ilm.openexr-image", parents: ["public.image"], extensions: ["exr"]),
        Declaration("com.kodak.flashpix.image", parents: ["public.image"], extensions: ["fpx"],
                    mimeTypes: ["image/fpx", "application/vnd.fpx"]),
        Declaration("com.j2.jfx-fax", parents: ["public.fax"], extensions: ["jfx"]),
        Declaration("com.js.efx-fax", parents: ["public.fax"], extensions: ["efx"], mimeTypes: ["image/efax"]),
        Declaration("com.digidesign.sd2-audio", parents: ["public.audio"], extensions: ["sd2"]),
        Declaration("com.real.realmedia", parents: ["public.movie"], extensions: ["rm"],
                    mimeTypes: ["application/vnd.rn-realmedia"]),
        Declaration("com.real.realaudio", parents: ["public.audio"], extensions: ["ram", "ra"],
                    mimeTypes: ["audio/vnd.rn-realaudio", "audio/x-pn-realaudio"]),
        Declaration("com.real.smil", parents: ["public.xml"], extensions: ["smil"], mimeTypes: ["application/smil"]),
        Declaration("com.allume.stuffit-archive", parents: ["public.data", "public.archive"], extensions: ["sit", "sitx"],
                    mimeTypes: ["application/x-stuffit", "application/x-sit", "application/stuffit"]),
        Declaration("public.json", parents: ["public.text"], extensions: ["json"]),
        Declaration("public.zip-archive", parents: ["public.data", "public.archive"], extensions: ["zip"]),
        Declaration("public.heic", parents: ["public.heif-standard", "public.image"]),
        Declaration("org.webmproject.webp", parents: ["public.image"]),
        Declaration("public.svg-image", parents: ["public.image"]),
        Declaration("public.comma-separated-values-text"),
    ]

    private static let declarationsByIdentifier = Dictionary(
        uniqueKeysWithValues: declarations.map { ($0.identifier, $0) }
    )

    private static let filenameTypes: [String: String] = {
        var identifiers: [String: String] = [:]
        for declaration in declarations {
            for tag in declaration.filenameExtensions where identifiers[tag] == nil {
                identifiers[tag] = declaration.identifier
            }
        }
        // The oracle resolves the shared AIFF tag to the uncompressed audio type.
        identifiers["aiff"] = "public.aiff-audio"
        return identifiers
    }()

    static func conformance(_ identifier: String, to target: String) -> Bool {
        let identifier = identifier.lowercased()
        let target = target.lowercased()
        if identifier == target { return true }
        guard declarationsByIdentifier[target] != nil else { return false }

        var pending = [identifier]
        var visited: Set<String> = []
        while let candidate = pending.popLast() {
            if candidate == target { return true }
            if visited.insert(candidate).inserted, let declaration = declarationsByIdentifier[candidate] {
                pending.append(contentsOf: declaration.parents)
            }
        }
        return false
    }

    static func identifier(for filenameExtension: String) -> String {
        let tag = filenameExtension.lowercased().decomposedStringWithCanonicalMapping
        if let identifier = filenameTypes[tag] { return identifier }
        return dynamicFilenameIdentifier(tag)
    }

    private static func dynamicFilenameIdentifier(_ tag: String) -> String {
        // The recorded filename tags decode as "1=" followed by the extension.
        let alphabet = Array("abcdefghkmnpqrstuvwxyz0123456789".utf8)
        var encoded = Array("dyn.a".utf8)
        var bits = 0
        var pending = 0
        for byte in ("1=" + tag).utf8 {
            pending = (pending << 8) | Int(byte)
            bits += 8
            while bits >= 5 {
                bits -= 5
                encoded.append(alphabet[pending >> bits])
                pending &= (1 << bits) - 1
            }
        }
        if bits > 0 { encoded.append(alphabet[pending << (5 - bits)]) }
        return String(decoding: encoded, as: UTF8.self)
    }

    // Preferred tags recorded for unnamed temporary representations.
    private static let preferredFilenameExtensions = [
        "public.jpeg": "jpeg",
        "public.utf8-plain-text": "txt",
    ]

    static func filenameExtension(for identifier: String) -> String? {
        let identifier = identifier.lowercased()
        return preferredFilenameExtensions[identifier]
            ?? declarationsByIdentifier[identifier]?.filenameExtensions.first
    }
}
