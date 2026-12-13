// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Part 4 of 6 of one fixed identifier list: ja through naq.
func probe_Foundation_String_format_locale_symbols_domain_4(_ r: Recorder) {
    let identifiers = """
        ja ja_JP jbo jbo_001 jgo jgo_CM jmc jmc_TZ jv jv_ID
        ka ka_GE kab kab_DZ kaj kaj_NG kam kam_KE kcg kcg_NG
        kde kde_TZ kea kea_CV kgp kgp_BR khq khq_ML ki ki_KE
        kk kk_Cyrl kk_Cyrl_KZ kk_KZ kkj kkj_CM kl kl_GL kln kln_KE
        km km_KH kn kn_IN ko ko_CN ko_KP ko_KR kok kok_Deva
        kok_Deva_IN kok_Latn kok_Latn_IN kpe kpe_GN kpe_LR ks ks_Arab ks_Arab_IN ks_Aran_IN
        ks_Deva ks_Deva_IN ksb ksb_TZ ksf ksf_CM ksh ksh_DE ku ku_TR
        kw kw_GB kxv kxv_Deva kxv_Deva_IN kxv_Latn kxv_Latn_IN kxv_Orya kxv_Orya_IN kxv_Telu
        kxv_Telu_IN ky ky_KG lag lag_TZ lb lb_LU lg lg_UG lij
        lij_IT lkt lkt_US lmo lmo_IT ln ln_AO ln_CD ln_CF ln_CG
        lo lo_LA lrc lrc_IQ lrc_IR lt lt_LT lu lu_CD luo
        luo_KE lut luy luy_KE lv lv_LV mai mai_IN mas mas_KE
        mas_TZ mer mer_KE mfe mfe_MU mg mg_MG mgh mgh_MZ mgo
        mgo_CM mi mi_NZ mic mic_CA mid mid_IQ mk mk_MK ml
        ml_IN mn mn_MN mni mni_Beng mni_Beng_IN mni_Mtei mni_Mtei_IN moh moh_CA
        mr mr_IN ms ms_Arab ms_Arab_BN ms_Arab_MY ms_BN ms_ID ms_MY ms_SG
        mt mt_MT mua mua_CM mus mus_US my my_MM myv myv_RU
        mzn mzn_IR naq
        """
    for identifier in identifiers.split(whereSeparator: { $0.isWhitespace }).map(String.init) {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.1f|%e", locale: locale, -1234567, 12345.5, 1234.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
