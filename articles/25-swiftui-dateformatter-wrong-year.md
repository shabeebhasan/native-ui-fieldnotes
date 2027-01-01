# Fix the wrong year in SwiftUI dates with yyyy instead of YYYY

A receipt dated January 1, 2027 turns into `2026-01-01` in the export. The month and day look right. The database holds the correct date. Before changing how the app stores timestamps, print the same value with two different year patterns.

In the simulator recording, the purchase date stays visible above the exported date. Switch from Week year to Calendar year and the two agree. The December example shows the same mistake moving a receipt a year *forward*.

## Reproduce the failure with one date

The [SwiftUI receipt study](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L738) accepts a fixed date from the picker. This smaller example uses the same settings. Run it in a Swift playground.

```swift
import Foundation

let formatter = DateFormatter()
formatter.locale = Locale(identifier: "en_US_POSIX")
formatter.calendar = Calendar(identifier: .iso8601)
formatter.timeZone = TimeZone(secondsFromGMT: 0)
formatter.dateFormat = "yyyy-MM-dd"

if let purchase = formatter.date(from: "2027-01-01") {
    formatter.dateFormat = "YYYY-MM-dd"
    print(formatter.string(from: purchase)) // 2026-01-01
    formatter.dateFormat = "yyyy-MM-dd"
    print(formatter.string(from: purchase)) // 2027-01-01
}
```

Parse the input once. Changing the parser at the same time as the output pattern would make it harder to tell which step caused the error.

## Why the two years disagree

Apple’s [date formatting guide](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/DataFormatting/Articles/dfDateFormatting10_4.html) distinguishes the calendar year, lowercase `y`, from the [year that owns a week](https://developer.apple.com/documentation/foundation/date/formatstyle/symbol/yearforweekofyear), uppercase `Y`.

An ISO week begins on Monday and belongs to the year containing its Thursday. Friday, January 1, 2027 shares a week with Thursday, December 31, 2026. Combining the week year with the calendar month and day creates a plausible but incorrect date. Keep the week year for reports grouped by ISO week number.

## Add two boundary cases and a control

| Purchase date | YYYY-MM-dd | yyyy-MM-dd |
| --- | --- | --- |
| 2027-01-01 | 2026-01-01 | 2027-01-01 |
| 2024-12-30 | 2025-12-30 | 2024-12-30 |
| 2027-01-04 | 2027-01-04 | 2027-01-04 |

All three cases passed against the sample’s formatter. Try January 4 manually. Both outputs match, which explains how a test using an ordinary date can miss this bug.

The demo targets iOS 16 and later. It fixes the calendar and time zone to make the test repeatable. In production, choose the time zone that defines the transaction day for the business. Use a localized date style for a customer-facing label and reserve a fixed [DateFormatter](https://developer.apple.com/documentation/foundation/DateFormatter) pattern for an agreed export format.
