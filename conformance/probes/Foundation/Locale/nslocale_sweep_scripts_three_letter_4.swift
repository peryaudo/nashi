// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_sweep_scripts_three_letter_4(_ r: Recorder) {
    let languages: [String] = """
        sag| sah| sam| san| saq| sas| sat| saz| sba| sbp| scc| scn| sco| scr| sdc| sdh| see| seh| sei| \
        sel| ses| sga| sgs| shi| shn| shp| shu| sid| sin| sjd| sje| sju| sli| slk| slo| slv| sly| sma| \
        sme| smj| smn| smo| sms| sna| snd| snk| sog| som| sot| spa| spy| sqi| src| srd| srn| srp| srr| \
        ssw| ssy| stq| suk| sun| sus| sux| swa| swb| swc| swe| swh| syc| syr| szl| tah| tam| tat| tcy| \
        tel| tem| teo| ter| tet| tgk| tgl| tha| tib| tig| tir| tiv| tkl| tkr| tlh| tli| tly| tmh| tog| \
        tok| ton| tpi| tru| trv| tsd| tsi| tsn| tso| ttq| ttt| tuk| tum| tur| tvl| twi| twq| tyv| tzm| \
        udm| uga| uig| ukr| umb| umu| und| urd| uzb| uzn| vai| vec| ven| vep| vie| vls| vmf| vmw| vol| \
        vot| vro| vun| wae| wal| war| was| wbp| wel| wln| wol| wuu| xal| xho| xmf| xnr| xog| xpe| xsl| \
        yao| yap| yav| ybb| ydd| yid| yor| yrl| yue| zai| zap| zbl| zea| zen| zgh| zha| zho| zsm| zul| \
        zun| zxx| zyb| zza|
        """.split(separator: "|").map { String($0.drop { $0 == " " }) }
    let scripts: [String] = "Adlm Arab Aran Armn Beng Cans Cher Cyrl Deva Ethi Fony Geor Grek Gujr Guru Hang Hani Hans Hant Hebr Java Jpan Kata Khmr Knda Kore Laoo Latn Meet Mlym Mong Mtei Mymr Nkoo Olck Orya Rohg Scri Sinh Syrc Taml Telu Tfng Thaa Thai Tibt Vaii Yiii".split(separator: " ").map { String($0) }
    var inputs: [(String, String)] = []
    for x in languages {
        for s in scripts {
            inputs.append((x + "_" + s, s))
            inputs.append((x + "-" + s, s))
        }
        inputs.append((x + "_Latn_US", "Latn"))
        inputs.append((x + "-Latn-US", "Latn"))
    }
    var changed: [String] = []
    for (s, script) in inputs {
        autoreleasepool {
            let n = NSLocale(localeIdentifier: s)
            let id = n.languageIdentifier
            let code = n.scriptCode ?? "nil"
            if id != s.replacingOccurrences(of: "_", with: "-") || code != script {
                changed.append(s + ">" + id + "|" + code)
            }
        }
    }
    r.record("inputs", inputs.count)
    r.record("changed", changed)
}
