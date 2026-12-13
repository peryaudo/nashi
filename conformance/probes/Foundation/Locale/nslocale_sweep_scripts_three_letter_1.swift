// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_sweep_scripts_three_letter_1(_ r: Recorder) {
    let languages: [String] = """
        aar| abk| ace| ach| ada| ady| aeb| afh| afr| agq| ain| aju| aka| akk| akz| alb| ale| aln| als| \
        alt| amh| ang| anp| apw| ara| arb| arc| arg| arm| arn| aro| arp| arq| ars| arw| ary| arz| asa| \
        ase| asm| ast| ava| ave| avk| awa| aym| ayr| aze| azj| bak| bal| bam| ban| baq| bar| bas| bax| \
        bbc| bbj| bcc| bcl| bej| bel| bem| ben| ber| bew| bez| bfd| bfq| bgc| bgn| bho| bih| bik| bin| \
        bis| bjd| bjn| bkm| bla| blo| bod| bos| bpy| bqi| bra| bre| brh| brx| bss| bua| bug| bul| bum| \
        bur| bxk| bxr| byn| byv| cad| car| cat| cay| cch| ccp| ceb| ces| cgg| cha| chb| che| chg| chi| \
        chk| chm| chn| cho| chp| chr| chu| chv| chy| cic| ckb| cld| cmn| cop| cor| cos| cps| cre| crh| \
        csb| cst| csw| cwd| cym| cze| daf| dak| dan| dar| dav| del| den| deu| dgo| dgr| dhd| dik| din| \
        diq| div| dje| doi| dsb| dtp| dua| dum| dut| dyo| dyu| dzg| dzo| ebu| efi| egl| egy| eka| ekk| \
        ell| elx| emk| eng| enm| epo|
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
