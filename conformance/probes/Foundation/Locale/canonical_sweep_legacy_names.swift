// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_canonical_sweep_legacy_names(_ r: Recorder) {
    let names: [String] = """
        Afrikaans| Albanian| Amharic| Arabic| Armenian| Assamese| Aymara| Azerbaijani| Basque| \
        Belarusian| Belorussian| Bengali| Brazilian Portugese| Brazilian Portuguese| Breton| \
        Bulgarian| Burmese| Byelorussian| Catalan| Chewa| Chichewa| Chinese| Chinese, Simplified| \
        Chinese, Traditional| Chinese, Tradtional| Croatian| Czech| Danish| Dutch| Dzongkha| English| \
        Esperanto| Estonian| Faroese| Farsi| Finnish| Flemish| French| Galician| Gallegan| Georgian| \
        German| Greek| Greenlandic| Guarani| Gujarati| Hawaiian| Hebrew| Hindi| Hungarian| Icelandic| \
        Indonesian| Inuktitut| Irish| Italian| Japanese| Javanese| Kalaallisut| Kannada| Kashmiri| \
        Kazakh| Khmer| Kinyarwanda| Kirghiz| Korean| Kurdish| Lao| Latin| Latvian| Lithuanian| \
        Macedonian| Malagasy| Malay| Malayalam| Maltese| Manx| Marathi| Moldavian| Mongolian| Nepali| \
        Norwegian| Nyanja| Nynorsk| Oriya| Oromo| Panjabi| Pashto| Persian| Polish| Portuguese| \
        Portuguese, Brazilian| Punjabi| Pushto| Quechua| Romanian| Ruanda| Rundi| Russian| Sami| \
        Sanskrit| Scottish| Serbian| Simplified Chinese| Sindhi| Sinhalese| Slovak| Slovenian| Somali| \
        Spanish| Sundanese| Swahili| Swedish| Tagalog| Tajik| Tajiki| Tamil| Tatar| Telugu| Thai| \
        Tibetan| Tigrinya| Tongan| Traditional Chinese| Turkish| Turkmen| Uighur| Ukrainian| Urdu| \
        Uzbek| Vietnamese| Welsh| Yiddish| ar_??| az.Ar| az.Cy| az.La| be_??| bn_??| bo_??| br_??| \
        cy_??| de-96| de_96| de_??| el.El-P| en-ascii| en_??| eo_??| es_??| es_XL| fr_??| ga-dots| \
        ga-dots_IE| ga.Lg| ga.Lg_IE| gd_??| gv_??| jv.La| jw.La| kk.Cy| kl.La| kl.La_GL| lp_??| mk_??| \
        mn.Cy| mn.Mn| ms.Ar| ms.La| nl-be| nl-be_BE| no-NO| no-NO_NO| pa_??| sa.Dv| sl_??| sr_??| \
        su.La| yi.He| zh-simp| zh-trad| zh.Ha-S| zh.Ha-S_CN| zh.Ha-T| zh.Ha-T_TW| art-lojban| i-ami| \
        i-bnn| i-hak| i-klingon| i-lux| i-navajo| i-pwn| i-tao| i-tay| i-tsu| no-bok| no-nyn| \
        sgn-be-fr| sgn-be-nl| sgn-ch-de| zh-cdo| zh-cjy| zh-cmn| zh-cpx| zh-czh| zh-czo| zh-gan| \
        zh-guoyu| zh-hak| zh-hakka| zh-hsn| zh-min-nan| zh-mnp| zh-nan| zh-wuu| zh-xiang| zh-yue| \
        aa_SAAHO| no_BOKMAL| no_NYNORSK| zh_min_nan| en_UK| en_TP| cs_CS| sk_CS| sh_HR| sh_CS| sh_YU|
        """.split(separator: "|").map { String($0.drop { $0 == " " }) }
    var inputs: [String] = []
    for x in names {
        inputs += [x, x + "_US", x + "-US", x.lowercased(), x.uppercased()]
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
