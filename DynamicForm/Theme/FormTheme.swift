//
//  FormTheme.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let r, g, b: Double

        switch hex.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255
            g = Double((int >> 8)  & 0xFF) / 255
            b = Double(int         & 0xFF) / 255

        default:
            r = 0; g = 0; b = 0
        }

        self.init(red: r, green: g, blue: b)
    }
}

struct AppTheme {
    let background: Color
    let text: Color
    let border: Color
    let error: Color

    init(from model: FormThemeModel) {
        self.background = Color(hex: model.backgroundColor)
        self.text       = Color(hex: model.textColor)
        self.border     = Color(hex: model.borderColor)
        self.error      = Color(hex: model.errorColor)
    }
}

private struct AppThemeKey: EnvironmentKey {
    static let defaultValue = AppTheme(
        from: FormThemeModel(
            backgroundColor: "#FFFFFF",
            textColor: "#111827",
            borderColor: "#D1D5DB",
            errorColor: "#B91C1C"
        )
    )
}

extension EnvironmentValues {
    var appTheme: AppTheme {
        get { self[AppThemeKey.self] }
        set { self[AppThemeKey.self] = newValue }
    }
}
