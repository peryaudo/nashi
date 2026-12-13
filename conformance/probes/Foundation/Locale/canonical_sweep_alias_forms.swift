// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_sweep_alias_forms(_ r: Recorder) {
    let aliases: [String] = """
        aar| abk| afr| aju| aka| alb| als| amh| ara| arb| arg| arm| asm| ava| ave| aym| ayr| aze| azj| \
        bak| bam| baq| bcc| bcl| bel| ben| bh| bih| bis| bjd| bod| bos| bre| bul| bur| bxk| bxr| cat| \
        ces| cha| che| chi| chu| chv| cld| cmn| cor| cos| cre| cwd| cym| cze| daf| dan| deu| dgo| dhd| \
        dik| diq| div| dut| dzo| ekk| ell| emk| eng| epo| esk| est| eus| ewe| fao| fas| fat| fij| fin| \
        fra| fre| fry| fuc| ful| gaz| gbo| geo| ger| gla| gle| glg| glv| gno| gre| grn| gug| guj| gya| \
        hat| hau| hbs| hdn| hea| heb| her| him| hin| hmo| hrv| hun| hye| ibo| ice| ido| iii| ike| iku| \
        ile| in| ina| ind| ipk| isl| ita| iw| jav| jaw| ji| jpn| jw| kal| kan| kas| kat| kau| kaz| \
        khk| khm| kik| kin| kir| kmr| knc| kng| knn| kom| kon| kor| kpv| kua| kur| lao| lat| lav| lbk| \
        lim| lin| lit| ltz| lub| lug| lvs| mac| mal| mar| may| mhr| mkd| mlg| mlt| mo| mol| mon| msa| \
        mup| mya| nau| nav| nbl| nde| ndo| nep| nld| nno| no| nob| nor| nya| oci| ojg| oji| ori| orm| \
        oss| pan| pbu| per| pes| pli| plt| pnb| pol| por| prs| pus| que| qxp| rmy| roh| ron| rum| run| \
        rus| sag| san| scc| scr| sh| sin| slk| slo| slv| sme| smo| sna| snd| som| sot| spa| spy| sqi| \
        src| srd| srp| ssw| sun| swa| swc| swe| swh| tah| tam| tat| tel| tgk| tgl| tha| tib| tir| tl| \
        ton| tsn| tso| ttq| tuk| tur| tw| twi| uig| ukr| umu| urd| uzb| uzn| ven| vie| vol| wel| wln| \
        wol| xho| xpe| xsl| ydd| yid| yor| zai| zha| zho| zsm| zul| zyb|
        """.split(separator: "|").map { String($0.drop { $0 == " " }) }
    let scripts: [String] = "Latn Cyrl Arab Hebr".split(separator: " ").map { String($0) }
    var inputs: [String] = []
    for x in aliases {
        inputs += [x, x + "_US", x + "-US"]
        for s in scripts {
            inputs += [x + "_" + s, x + "-" + s, x + "_" + s + "_US", x + "-" + s + "-US"]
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
