// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_sweep_script_forms_other(_ r: Recorder) {
    let aliases: [String] = """
        aar| afr| aka| als| ara| arg| asm| ave| ayr| azj| bam| bcc| bel| bh| bis| bod| bre| bur| bxr| \
        ces| che| chu| cld| cor| cre| cym| daf| deu| dhd| diq| dut| ekk| emk| epo| est| ewe| fas| fij| \
        fra| fry| ful| gbo| ger| gle| glv| gre| gug| gya| hau| hdn| heb| him| hmo| hun| ibo| ido| ike| \
        ile| ina| ipk| ita| jav| ji| jw| kan| kat| kaz| khm| kin| kmr| kng| kom| kor| kua| lao| lav| \
        lim| lit| lub| lvs| mal| may| mkd| mlt| mol| msa| mya| nav| nde| nep| nno| nob| nya| ojg| ori| \
        oss| pbu| pes| plt| pol| prs| que| rmy| ron| run| sag| scc| sh| slk| slv| smo| snd| sot| spy| \
        src| srp| sun| swc| swh| tam| tel| tgl| tib| tl| tsn| ttq| tur| twi| ukr| urd| uzn| vie| wel| \
        wol| xpe| ydd| yor| zha| zsm| zyb|
        """.split(separator: "|").map { String($0.drop { $0 == " " }) }
    let scripts: [String] = "Deva Guru Hans Grek".split(separator: " ").map { String($0) }
    var inputs: [String] = []
    for x in aliases {
        for s in scripts {
            inputs += [x + "_" + s + "_GB", x + "-" + s + "-RS"]
        }
    }
    var changed: [String] = []
    for s in inputs {
        autoreleasepool {
            let c = Locale.canonicalIdentifier(from: s)
            let l = Locale.canonicalLanguageIdentifier(from: s)
            if c != s || l != s.replacingOccurrences(of: "_", with: "-") {
                changed.append(s + ">" + c + "|" + l)
            }
        }
    }
    r.record("inputs", inputs.count)
    r.record("changed", changed)
}
