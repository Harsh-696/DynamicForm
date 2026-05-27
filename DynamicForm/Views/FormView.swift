//
//  FormView.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import SwiftUI

struct FormView: View {
    
    @StateObject private var viewModel = FormViewModel()
    
    var body: some View {
        Group {
            switch viewModel.loadingState {
                
            case .idle, .loading:
                loadingView
                
            case .success:
                if let theme = viewModel.theme,
                   let payload = viewModel.payload {
                    mainForm(theme: theme, payload: payload)
                }
                
            case .failure(let reason):
                errorView(reason: reason)
            }
        }
    }
    
    private func mainForm(
        theme: AppTheme,
        payload: FormPayload
    ) -> some View {
        ZStack(alignment: .bottom) {
            theme.background
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    
                    Text(payload.formTitle)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(theme.text)
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                        .padding(.bottom, 16)
                    
                    Divider()
                        .background(theme.border.opacity(0.3))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                    
                    ForEach(viewModel.sortedFields) { field in
                        ComponentRegistry.view(
                            for: field,
                            viewModel: viewModel
                        )
                    }
                    
                    if !viewModel.errors.isEmpty
                        && viewModel.showValidationErrors {
                        errorBanner(theme: theme)
                    }
                    
                    Spacer()
                        .frame(height: 100)
                }
            }
            
            saveButton(theme: theme)
        }
        .environment(\.appTheme, theme)
        .alert(
            "Form Submitted",
            isPresented: $viewModel.showSuccessAlert
        ) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your form has been submitted successfully. Check the Xcode console for the output values.")
        }
    }
    
    private func saveButton(theme: AppTheme) -> some View {
        Button {
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil,
                from: nil,
                for: nil
            )
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                viewModel.validateAndSave()
            }
        } label: {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                Text("Save")
                    .fontWeight(.semibold)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(theme.border)
            .cornerRadius(12)
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(
            theme.background
                .opacity(0.95)
                .ignoresSafeArea()
        )
    }
    
    private func errorBanner(theme: AppTheme) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(theme.error)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Please fix the following:")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(theme.error)
                
                ForEach(
                    Array(viewModel.errors.values),
                    id: \.self
                ) { error in
                    Text("• \(error)")
                        .font(.caption)
                        .foregroundColor(theme.error)
                }
            }
            
            Spacer()
        }
        .padding(12)
        .background(theme.error.opacity(0.08))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(theme.error.opacity(0.3), lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("Loading form...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func errorView(reason: String) -> some View {
        VStack(spacing: 20) {
            
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.orange)
            
            Text("Failed to Load Form")
                .font(.title3)
                .fontWeight(.bold)
            
            Text(reason)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Button {
                viewModel.loadForm()
            } label: {
                Text("Retry")
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    FormView()
}
