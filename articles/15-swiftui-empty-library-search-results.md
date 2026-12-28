# Empty library or no matches in SwiftUI?

Search a shelf of six albums for “cobalt” and you get zero rows. Remove all six albums while leaving “cobalt” in the field. The row count stays at zero, but now a Clear search button would lead straight to another empty screen.

In the simulator recording, watch the switch beside Include sample albums. When it turns off, the query stays visible and the button changes to Add sample albums. That transition is the quickest way to catch a bug in a view that only checks whether its filtered array is empty.

## Make the decision before rendering rows

Keep the original collection available until you’ve decided what the user can do next. Here’s the entire decision from [the SwiftUI study](https://github.com/shabeebhasan/native-ui-fieldnotes/blob/main/ios/Fieldnotes/FieldnotesApp.swift#L399-L412). You can run it in a playground with Foundation.

```swift
import Foundation

enum LibraryResult: Equatable {
    case emptyLibrary
    case noMatches(String)
    case matches([Int])

    static func resolve(_ titles: [String], query: String) -> LibraryResult {
        guard !titles.isEmpty else { return .emptyLibrary }
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let ids = titles.indices.filter {
            term.isEmpty || titles[$0].localizedCaseInsensitiveContains(term)
        }
        return ids.isEmpty ? .noMatches(term) : .matches(ids)
    }
}

let shelf = ["Afterglow", "Blue hour"]
assert(LibraryResult.resolve(shelf, query: " BLUE ") == .matches([1]))
assert(LibraryResult.resolve(shelf, query: "cobalt") == .noMatches("cobalt"))
assert(LibraryResult.resolve([], query: "cobalt") == .emptyLibrary)
```

The guard gives an empty collection priority even when someone has already typed a query. Trimming the input lets a few accidental spaces show every album. The field keeps the original text, so typing a space between two words won’t move the cursor.

The indices refer to the original shelf. That keeps the right cover beside Blue hour when it becomes the first visible result. Two albums with identical names also get distinct rows. This works for a fixed sample array. For a collection that people can reorder or edit, give each album a persistent ID and filter the models directly.

## Give each empty state one way out

On iOS 17 and later, [ContentUnavailableView.search(text:)](https://developer.apple.com/documentation/swiftui/contentunavailableview/search%28text%3A%29) can show the term that produced no matches. Passing it explicitly works with the plain TextField in this demo. The iOS 16 branch uses a text label. Both branches share a button that clears the query.

Adding sample albums restores the collection and clears the query in the same action. Skip that second assignment and the newly added albums would immediately disappear behind the old filter.

## Test the transition in both directions

Open study 15, enter “blue” and check that Blue hour keeps its yellow cover. Change the term to “cobalt” and tap Clear search. All six records should return. Enter “cobalt” again, switch off the sample albums and tap Add sample albums. Check both the restored rows and the blank field.

For a remote library, wait until the initial request succeeds before running this decision. A timeout needs a retry action. Offering to create records while the existing collection is still loading can leave someone wondering where their music went.
