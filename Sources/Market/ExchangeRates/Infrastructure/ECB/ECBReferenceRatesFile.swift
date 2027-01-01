import Foundation

enum ECBReferenceRatesFile {
    static func referenceRates(from body: Data) throws -> EURReferenceRates {
        guard let text = String(data: body, encoding: .utf8) else {
            throw ExchangeRateError.providerUnavailable
        }

        var lines = text.split(whereSeparator: \.isNewline).map(String.init)
        guard !lines.isEmpty else {
            throw ExchangeRateError.providerUnavailable
        }
        let header = fields(of: lines.removeFirst())
        guard
            let currencyColumn = header.firstIndex(of: "CURRENCY"),
            let periodColumn = header.firstIndex(of: "TIME_PERIOD"),
            let valueColumn = header.firstIndex(of: "OBS_VALUE")
        else {
            throw ExchangeRateError.providerUnavailable
        }

        var unitsPerEUR: [String: Decimal] = [:]
        var publishedOn: Date?
        for line in lines where !line.isEmpty {
            let row = fields(of: line)
            guard row.count > max(currencyColumn, periodColumn, valueColumn) else {
                throw ExchangeRateError.providerUnavailable
            }
            let currency = CurrencyCodes.normalized(row[currencyColumn])
            guard
                !currency.isEmpty,
                let rate = decimal(row[valueColumn]),
                rate > .zero
            else {
                throw ExchangeRateError.providerUnavailable
            }
            let day = try day(from: row[periodColumn])
            if let publishedOn, publishedOn != day {
                throw ExchangeRateError.providerUnavailable
            }

            publishedOn = day
            unitsPerEUR[currency] = rate
        }

        guard let publishedOn, !unitsPerEUR.isEmpty else {
            throw ExchangeRateError.providerUnavailable
        }
        return try EURReferenceRates(publishedOn: publishedOn, unitsPerEUR: unitsPerEUR)
    }

    static func day(from text: String) throws -> Date {
        let parts = text.split(separator: "-", omittingEmptySubsequences: false)
        guard
            parts.count == 3,
            let year = Int(parts[0]),
            let month = Int(parts[1]),
            let day = Int(parts[2])
        else {
            throw ExchangeRateError.providerUnavailable
        }

        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day

        var calendar = Calendar(identifier: .gregorian)
        guard let utc = TimeZone(secondsFromGMT: 0) else {
            throw ExchangeRateError.providerUnavailable
        }
        calendar.timeZone = utc
        guard let date = calendar.date(from: components) else {
            throw ExchangeRateError.providerUnavailable
        }
        return date
    }

    private static func fields(of line: String) -> [String] {
        var fields: [String] = []
        var current = ""
        var insideQuotes = false

        for character in line {
            switch character {
            case "\"":
                insideQuotes.toggle()
            case "," where !insideQuotes:
                fields.append(current)
                current = ""
            default:
                current.append(character)
            }
        }
        fields.append(current)

        return fields.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    private static func decimal(_ text: String) -> Decimal? {
        Decimal(string: text, locale: Locale(identifier: "en_US_POSIX"))
    }
}
