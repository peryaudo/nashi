// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_sweep_scripts_three_letter_2(_ r: Recorder) {
    let languages: [String] = """
        esk| est| esu| eus| ewe| ewo| ext| fan| fao| fas| fat| fij| fil| fin| fit| fon| fra| frc| fre| \
        frm| fro| frp| frr| frs| fry| fuc| ful| fur| gaa| gag| gan| gay| gaz| gba| gbo| gbz| geo| ger| \
        gez| gil| gla| gle| glg| glk| glv| gmh| gno| goh| gom| gon| gor| got| grb| grc| gre| grn| gsw| \
        guc| gug| guj| gur| guz| gwi| gya| hai| hak| hat| hau| haw| hbs| hch| hdn| hea| heb| her| hif| \
        hil| him| hin| hit| hmn| hmo| hrv| hsb| hsn| hun| hup| hye| iba| ibb| ibo| ice| ido| iii| ike| \
        iku| ile| ilo| ina| ind| inh| ipk| isc| isl| ita| izh| jam| jav| jaw| jbo| jgo| jmc| jpn| jpr| \
        jrb| jut| kaa| kab| kac| kaj| kal| kam| kan| kas| kat| kau| kaw| kaz| kbd| kbl| kcg| kde| kea| \
        ken| kfo| kgp| kha| khk| khm| kho| khq| khw| kik| kin| kir| kiu| kkj| kln| kmb| kmr| knc| kng| \
        knn| koi| kok| kom| kon| kor| kos| kpe| kpv| krc| kri| krj| krl| kru| ksb| ksf| ksh| kua| kum| \
        kur| kut| kxv| lad| lag| lah|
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
