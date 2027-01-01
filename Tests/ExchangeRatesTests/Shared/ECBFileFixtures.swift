import Foundation

enum ECBFileFixtures {
    static let day = "2026-12-31"

    static let standardHeader = "KEY,FREQ,CURRENCY,CURRENCY_DENOM,EXR_TYPE,EXR_SUFFIX,TIME_PERIOD,OBS_VALUE,OBS_STATUS,OBS_CONF,OBS_COM,TITLE"

    static let headerWithoutObservationValue = "KEY,CURRENCY,TIME_PERIOD"

    static func daily() -> Data {
        file(
            header: standardHeader,
            rows: [
                ("USD", day, "1.25"),
                ("CAD", day, "1.50"),
                ("AUD", day, "1.60"),
                ("SEK", day, "11.00"),
            ]
        )
    }

    static func file(
        header: String,
        rows: [(currency: String, period: String, value: String)]
    ) -> Data {
        let lines = rows.map { row in
            "EXR.D.\(row.currency).EUR.SP00.A,D,\(row.currency),EUR,SP00,A,\(row.period),\(row.value),A,F,,"
                + "\"Euro/\(row.currency), reference rate, 2:15 pm (C.E.T.)\""
        }
        return Data(([header] + lines).joined(separator: "\r\n").utf8)
    }
}
