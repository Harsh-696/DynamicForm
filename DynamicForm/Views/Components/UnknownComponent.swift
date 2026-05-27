//
//  UnknownComponent.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import SwiftUI

struct UnknownComponent: View {
    let field: FormField
    
    var body: some View {
        #if DEBUG
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(Color(.systemOrange))
                
                Text("Unknown field type : \(field.type.rawValue) id : \(field.id)")
                    .font(.caption)
                    .foregroundStyle(Color(.systemOrange))
            }
            .padding(8)
            .background(Color.orange.opacity(0.1))
            .cornerRadius(6)
        #else
            EmptyView()
        #endif
    }
}
