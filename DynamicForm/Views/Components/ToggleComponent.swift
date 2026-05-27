//
//  ToggleComponent.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import SwiftUI

struct ToggleComponent: View {
    
    let field: FormField
    @ObservedObject var viewModel: FormViewModel
    @Environment(\.appTheme) var theme
    
    private var toggleBinding: Binding<Bool> {
        Binding(
            get: { viewModel.toggleValues[field.id] ?? false },
            set: { newValue in
                viewModel.toggleValues[field.id] = newValue
                viewModel.clearError(for: field.id)
            }
        )
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    
                    HStack(spacing: 4) {
                        Text(field.label)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(theme.text)
                        
                        if field.required == true {
                            Text("*")
                                .foregroundStyle(theme.error)
                                .font(.subheadline)
                        }
                    }
                    
                    Text(toggleBinding.wrappedValue ? "Enabled" : "Disabled")
                        .font(.caption)
                        .foregroundStyle(
                            toggleBinding.wrappedValue
                            ? theme.border
                            : theme.text.opacity(0.4)
                        )
                }
                
                Spacer()
                
                Toggle("", isOn: toggleBinding)
                    .labelsHidden()
                    .tint(theme.border)
            }
            .padding(12)
            .background(theme.background)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(theme.border.opacity(0.3), lineWidth: 1)
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}
