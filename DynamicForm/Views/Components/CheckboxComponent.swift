//
//  CheckboxComponent.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import SwiftUI

struct CheckboxComponent: View {
    
    let field: FormField
    @ObservedObject var viewModel: FormViewModel
    @Environment(\.appTheme) var theme
    
    private var checkboxBinding: Binding<Bool> {
        Binding(
            get: { viewModel.checkboxValues[field.id] ?? false },
            set: { newValue in
                viewModel.checkboxValues[field.id] = newValue
                viewModel.clearError(for: field.id)
            }
        )
    }
    
    private var errorMessage: String? {
        viewModel.errors[field.id]
    }
    
    private var isChecked: Bool {
        viewModel.checkboxValues[field.id] ?? false
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            
            HStack(alignment: .top, spacing: 12) {
                
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        checkboxBinding.wrappedValue.toggle()
                    }
                } label: {
                    Image(systemName: isChecked
                          ? "checkmark.square.fill"
                          : "square"
                    )
                    .font(.title3)
                    .foregroundColor(
                        isChecked
                        ? theme.border
                        : theme.text.opacity(0.4)
                    )
                }
                .buttonStyle(.plain)
                .scaleEffect(isChecked ? 1.1 : 1.0)
                
                VStack(alignment: .leading, spacing: 4) {
                    if let metadata = field.metadata,
                       !metadata.isEmpty {
                        clickableLabel(metadata: metadata)
                    } else {
                        plainLabel
                    }
                    
                    if field.required == true && !isChecked {
                        Text("Required")
                            .font(.caption2)
                            .foregroundStyle(theme.text.opacity(0.4))
                    }
                }
            }
            .padding(12)
            .background(theme.background)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(
                        errorMessage != nil
                        ? theme.error
                        : theme.border.opacity(0.3),
                        lineWidth: errorMessage != nil ? 2 : 1
                    )
            )
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.15)) {
                    checkboxBinding.wrappedValue.toggle()
                }
            }
            
            if let error = errorMessage {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.caption)
                    Text(error)
                        .font(.caption)
                }
                .foregroundStyle(theme.error)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
    
    private var plainLabel: some View {
        Text(field.label)
            .font(.subheadline)
            .foregroundStyle(theme.text)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func clickableLabel(metadata: [String: String]) -> some View {
        
        let attributed = buildAttributedString(
            label: field.label,
            metadata: metadata
        )
        
        return Text(attributed)
            .font(.subheadline)
            .fixedSize(horizontal: false, vertical: true)
            .environment(\.openURL, OpenURLAction { url in
                UIApplication.shared.open(url)
                return .handled
            })
    }

    private func buildAttributedString(
        label: String,
        metadata: [String: String]
    ) -> AttributedString {
        
        var attributed = AttributedString(label)
        
        let linkColorHex = field.clickableTextColor ?? "#2563EB"
        let linkColor = Color(hex: linkColorHex)

        for (word, urlString) in metadata {
            
            guard let range = attributed.range(of: word) else {
                continue
            }
            
            if let url = URL(string: urlString) {
                attributed[range].link = url
                attributed[range].foregroundColor = linkColor
                attributed[range].underlineStyle = .single
            }
        }

        if let fullRange = attributed.range(of: label) {
            for run in attributed.runs {
                if run.link == nil {
                    let runRange = run.range
                    attributed[runRange].foregroundColor = theme.text
                }
            }
        }
        
        return attributed
    }
}
