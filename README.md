# DynamicForm — iOS Take-Home Exercise

## What This App Does

This is a single-screen iOS app that builds a form entirely from a JSON file. Instead of hardcoding "put a text field here, a dropdown there", the app reads a JSON payload and figures out what to show on its own.

Change the JSON → the form changes. No code changes needed.

---

## How I Built It

I used **MVVM** as the architecture pattern:

- **Models** — represent the JSON data as Swift structs
- **ViewModel** — loads the JSON, stores all form values, runs validation
- **Views** — just show what the ViewModel tells them to

On top of that I built a **Component Registry** — a single place that looks at each field's `type` and decides which SwiftUI component to show. FormView itself never needs to know about field types. If a new type gets added tomorrow, I create one new file and add one line to the registry — nothing else changes.

---

## Folder Structure

```
DynamicForm/
├── Models/
│   ├── FormField.swift       — what a single field looks like in Swift
│   └── FormPayload.swift     — the root JSON object (theme + fields)
│
├── ViewModels/
│   └── FormViewModel.swift   — loads JSON, holds state, validates
│
├── Views/
│   ├── FormView.swift        — the main screen
│   └── Components/
│       ├── ComponentRegistry.swift   — routes field type → correct view
│       ├── UnknownComponent.swift    — safety net for unknown types
│       ├── TextFieldComponent.swift  — handles all TEXT subtypes
│       ├── DropdownComponent.swift   — single and multi-select
│       ├── ToggleComponent.swift     — on/off toggle
│       └── CheckboxComponent.swift   — checkbox with optional links
│
├── Theme/
│   └── FormTheme.swift       — converts hex strings to SwiftUI Colors
│
├── Utilities/
│   └── String+Extensions.swift — small helpers (URL check, truncate etc.)
│
└── Resources/
    └── FormData.swift        — the JSON payload as a Swift string
```
---

## What I Implemented

**Required:**
- TEXT with all 5 subtypes — plain, multiline, number, URL, password
- DROPDOWN — both single select and multi-select
- TOGGLE — on/off switch with default value support
- CHECKBOX — with optional clickable links
- Fields sorted by `order` number, not by array position
- Hex color theming applied to the whole form
- Save button with inline validation errors per field
- App never crashes on unknown field types like COLOR_PICKER

**Optional (both done):**
- Clickable links inside checkbox labels using AttributedString
- Keyboard toolbar with Next and Done buttons using @FocusState

---

## 3 Product Decisions I Made

These are things the spec didn't define clearly. I had to decide.

---

### 1. What if default_value is longer than max_length?

The test payload has a campaign name with a 48-character default but max_length of 20. These two instructions contradict each other.

**I decided:** Truncate the default value to max_length when the form loads, and log a warning to the console. The character limit is a hard rule — it should always win. Showing "48/20" in the counter would look completely broken.

---

### 2. What if default_value comes as a boolean instead of a string?

The JSON spec implies default_value is always a string. But the test payload sends `"default_value": true` (a real boolean) for the toggle field. Standard Codable would crash on this.

**I decided:** Write a custom decoder that tries String first, then Bool, then Int, then Double — converting everything to String. Whatever the server sends, the app handles it without crashing.

---

### 3. When should validation errors appear?

The spec says show errors when required fields are missed, but doesn't say when.

**I decided:** Only validate on Save tap — not while typing. Showing errors before the user has finished is frustrating. After they hit Save once, errors clear field by field as they fix things, giving real-time feedback from that point onwards.

---

## What I Got Stuck On

### Empty options on a required dropdown

The `billing_account` field has `required: true` but `options: []`. My initial instinct was to skip validation for this field since the user cannot select anything from an empty list.

But after thinking about it more, I changed my perspective. If the server sends a required field with no options, that is **faulty data from the server** — not a reason to silently ignore the required contract. The app's job is to enforce what the JSON says. If `required: true`, the validation error should still show. It signals clearly that something is wrong with the data, rather than hiding the problem.

I had initially commented out the `continue` skip in `validateAndSave()` and kept the validation running as normal for this field. The error shows, the user sees it, and the responsibility falls correctly on the server to send valid data.

---

## What Would I Improve With More Time

1. **Unit tests for the JSON decoder** — I would write a few XCTest cases to verify that unknown field types map to `.unknown` without crashing, and that malformed JSON produces a proper failure state instead of a silent error.

2. **Scroll to first error field** — Right now when Save is pressed, errors appear inline but the user has to find them manually. I would add logic to automatically scroll to and focus the first invalid field so the experience feels more guided.

3. **Regex validation support** — Add an optional `regex` field in the JSON for TEXT components so the server can define custom validation rules like email format or phone number patterns without any app update needed.

---

## Running the App

1. Clone the repo
2. Open `DynamicForm.xcodeproj` in Xcode
3. Pick any iOS 16+ simulator
4. Press Cmd + R

No third-party dependencies. No setup needed.

To test with the All-in-One payload, swap the JSON string in `Resources/FormData.swift`.

---

## AI Tool Usage

Full record of AI interactions, what I accepted, what I changed, and what AI got wrong is in `AI_COLLABORATION_LOG.md`.
