//
//  FormPayload.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import Foundation

struct FormThemeModel: Codable {
    let backgroundColor: String
    let textColor: String
    let borderColor: String
    let errorColor: String
    
    enum CodingKeys: String, CodingKey {
        case backgroundColor = "background_color"
        case textColor = "text_color"
        case borderColor = "border_color"
        case errorColor = "error_color"
    }
}

struct FormPayload: Codable {
    let theme: FormThemeModel
    let formTitle: String
    let fields: [FormField]
    
    enum CodingKeys: String, CodingKey {
        case theme
        case formTitle = "form_title"
        case fields
    }
}
