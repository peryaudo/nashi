// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

// Part 6 of 6 of one fixed identifier list: sn_ZW through zu_ZA.
func probe_Foundation_String_format_locale_symbols_domain_6(_ r: Recorder) {
    let identifiers = """
        sn_ZW so so_DJ so_ET so_KE so_SO sq sq_AL sq_MK sq_XK
        sr sr_Cyrl sr_Cyrl_BA sr_Cyrl_ME sr_Cyrl_RS sr_Cyrl_XK sr_Latn sr_Latn_BA sr_Latn_ME sr_Latn_RS
        sr_Latn_XK ss ss_SZ ss_ZA st st_LS st_ZA su su_Latn su_Latn_ID
        sv sv_AX sv_FI sv_SE sw sw_CD sw_KE sw_TZ sw_UG syr
        syr_IQ syr_SY szl szl_PL ta ta_IN ta_LK ta_MY ta_SG te
        te_IN teo teo_KE teo_UG tg tg_TJ th th_TH ti ti_ER
        ti_ET tig tig_ER tk tk_TM tn tn_BW tn_ZA to to_TO
        tok tok_001 tr tr_CY tr_TR trv trv_TW ts ts_ZA tt
        tt_RU twq twq_NE tzm tzm_MA ug ug_CN uk uk_UA ur
        ur_Arab ur_Arab_IN ur_Arab_PK ur_Aran_IN ur_Aran_PK uz uz_Arab uz_Arab_AF uz_Cyrl uz_Cyrl_UZ
        uz_Latn uz_Latn_UZ vai vai_Latn vai_Latn_LR vai_Vaii vai_Vaii_LR ve ve_ZA vec
        vec_IT vi vi_VN vmw vmw_MZ vun vun_TZ wa wa_BE wae
        wae_CH wal wal_ET wo wo_SN xh xh_ZA xnr xnr_IN xog
        xog_UG yav yav_CM yi yi_UA yo yo_BJ yo_NG yrl yrl_BR
        yrl_CO yrl_VE yue yue_Hans yue_Hans_CN yue_Hant yue_Hant_CN yue_Hant_HK za za_CN
        zgh zgh_MA zh zh_Hans zh_Hans_CN zh_Hans_HK zh_Hans_JP zh_Hans_MO zh_Hans_MY zh_Hans_SG
        zh_Hant zh_Hant_CN zh_Hant_HK zh_Hant_JP zh_Hant_MO zh_Hant_MY zh_Hant_TW zu zu_ZA
        """
    for identifier in identifiers.split(whereSeparator: { $0.isWhitespace }).map(String.init) {
        let locale = Locale(identifier: identifier)
        let text = String(format: "%ld|%.1f|%e", locale: locale, -1234567, 12345.5, 1234.5)
        r.record(identifier, [locale.groupingSeparator ?? "nil", locale.decimalSeparator ?? "nil", text])
    }
}
