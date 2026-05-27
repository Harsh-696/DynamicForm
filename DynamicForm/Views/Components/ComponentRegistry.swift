//
//  ComponentRegistry.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import SwiftUI

struct ComponentRegistry {
    @ViewBuilder
    static func view(
        for field: FormField,
        viewModel: FormViewModel
    ) -> some View {
        
        switch field.type {
            
        case .text:
            TextFieldComponent(
                field: field,
                viewModel: viewModel
            )
            
        case .dropdown:
            DropDownComponent(
                field: field,
                viewModel: viewModel
            )
            
        case .toggle:
            ToggleComponent(
                field: field,
                viewModel: viewModel
            )
            
        case .checkbox:
            CheckboxComponent(
                field: field,
                viewModel: viewModel
            )
            
        case .unknown:
            UnknownComponent(
                field: field
            )
        }
    }
}
