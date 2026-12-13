// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_sweep_scripts_three_letter_3(_ r: Recorder) {
    let languages: [String] = """
        lam| lao| lat| lav| lbk| lez| lfn| lij| lim| lin| lit| liv| lkt| lmo| lol| loz| lrc| ltg| ltz| \
        lua| lub| lug| lui| lun| luo| lus| lut| luy| lvs| lzh| lzz| mac| mad| maf| mag| mai| mak| mal| \
        man| mar| mas| may| mde| mdf| mdh| mdr| men| mer| mfe| mga| mgh| mgo| mhr| mic| mid| min| mis| \
        mkd| mlg| mlt| mnc| mni| moh| mol| mon| mos| mrj| msa| mua| mul| mup| mus| mwl| mwr| mwv| mya| \
        mye| myv| mzn| nan| nap| naq| nau| nav| nbl| nde| ndo| nds| nep| new| nez| nia| niu| njo| nld| \
        nmg| nnh| nno| nnp| nob| nog| non| nor| nov| nqo| nso| nus| nwc| nya| nym| nyn| nyo| nzi| oci| \
        ojg| oji| ori| orm| osa| oss| ota| otk| oui| pag| pal| pam| pan| pap| pau| pbu| pcd| pcm| pdc| \
        pdt| peo| per| pes| pfl| phn| pli| plt| pms| pnb| pnt| pol| pon| por| pqm| prg| pro| prs| pus| \
        quc| que| qug| qxp| raj| rap| rar| rej| rgn| rhg| rif| rmy| rof| roh| rom| ron| rtm| rue| rug| \
        rum| run| rup| rus| rwk| sad|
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
