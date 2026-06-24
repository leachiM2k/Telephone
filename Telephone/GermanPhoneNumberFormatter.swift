//
//  GermanPhoneNumberFormatter.swift
//  Telephone

import Foundation
import PhoneNumberKit

// Formats telephone numbers using Google's libphonenumber metadata (via
// PhoneNumberKit), defaulting to the German numbering plan. National numbers
// are shown in national notation ("0178 7777948", "030 12345678"); numbers
// entered in international form keep the "+CC …" notation. Anything that does
// not parse (short codes, *#, service numbers) is returned unchanged.
@objc final class GermanPhoneNumberFormatter: NSObject {
    private static let utility = PhoneNumberUtility()

    @objc(formattedStringFromNumber:)
    static func formattedString(fromNumber raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return raw }
        do {
            let number = try utility.parse(trimmed, withRegion: "DE", ignoreType: true)
            let format: PhoneNumberFormat = trimmed.hasPrefix("+") ? .international : .national
            return utility.format(number, toType: format)
        } catch {
            return raw
        }
    }
}
