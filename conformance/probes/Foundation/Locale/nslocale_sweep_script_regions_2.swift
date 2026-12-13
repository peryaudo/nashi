// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_sweep_script_regions_2(_ r: Recorder) {
    let pairs: [String] = "ms:Arab ff:Latn ff:Adlm shi:Tfng shi:Latn vai:Vaii vai:Latn ku:Latn ku:Arab tg:Cyrl tg:Arab ug:Arab ug:Cyrl bs:Latn bs:Cyrl kk:Cyrl kk:Arab ky:Cyrl ky:Arab ha:Latn ha:Arab ur:Arab ur:Aran en:Latn".split(separator: " ").map { String($0) }
    let regions: [String] = """
        001| 150| 419| AC| AD| AE| AF| AG| AI| AL| AM| AN| AO| AQ| AR| AS| AT| AU| AW| AX| AZ| BA| BB| \
        BD| BE| BF| BG| BH| BI| BJ| BL| BM| BN| BO| BQ| BR| BS| BT| BU| BV| BW| BY| BZ| CA| CC| CD| \
        CF| CG| CH| CI| CK| CL| CM| CN| CO| CP| CQ| CR| CS| CU| CV| CW| CX| CY| CZ| DD| DE| DG| DJ| \
        DK| DM| DO| DZ| EA| EC| EE| EG| EH| ER| ES| ET| FI| FJ| FK| FM| FO| FR| FX| GA| GB| GD| GE| \
        GF| GG| GH| GI| GL| GM| GN| GP| GQ| GR| GS| GT| GU| GW| GY| HK| HM| HN| HR| HT| HU| IC| ID| \
        IE| IL| IM| IN| IO| IQ| IR| IS| IT| JE| JM| JO| JP| KE| KG| KH| KI| KM| KN| KP| KR| KW| KY| \
        KZ| LA| LB| LC| LI| LK| LR| LS| LT| LU| LV| LY| MA| MC| MD| ME| MF| MG| MH| MK| ML| MM| MN| \
        MO| MP| MQ| MR| MS| MT| MU| MV| MW| MX| MY| MZ| NA| NC| NE| NF| NG| NI| NL| NO| NP| NR| NT| \
        NU| NZ| OM| PA| PE| PF| PG| PH| PK| PL| PM| PN| PR| PS| PT| PW| PY| QA| RE| RO| RS| RU| RW| \
        SA| SB| SC| SD| SE| SG| SH| SI| SJ| SK| SL| SM| SN| SO| SR| SS| ST| SU| SV| SX| SY| SZ| TA| \
        TC| TD| TF| TG| TH| TJ| TK| TL| TM| TN| TO| TP| TR| TT| TV| TW| TZ| UA| UG| UK| UM| US| UY| \
        UZ| VA| VC| VE| VG| VI| VN| VU| WF| WS| XK| YE| YT| YU| ZA| ZM| ZR| ZW|
        """.split(separator: "|").map { String($0.drop { $0 == " " }) }
    var inputs: [(String, String)] = []
    for p in pairs {
        let x = p.split(separator: ":").map { String($0) }
        for g in regions {
            inputs.append((x[0] + "_" + x[1] + "_" + g, x[1]))
            inputs.append((x[0] + "-" + x[1] + "-" + g, x[1]))
        }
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
