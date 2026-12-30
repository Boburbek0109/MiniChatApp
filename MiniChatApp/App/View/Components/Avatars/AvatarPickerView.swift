//
//  AvatarPickerView.swift
//  MiniChatApp
//
//  Created by Bobur Sobirjanov on 12/30/26.
//

import SwiftUI

struct AvatarPickerView: View {
    
    @Binding var selectedAvatarID: String?
    let avatars = (1...20).map { number in
        String(format: "avatar_%02d", number)
    }
    let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(avatars, id: \.self) { avatar in
                    Button {
                        withAnimation(.spring()) {
                            selectedAvatarID = avatar
                        }
                    } label: {
                        AvatarView(avatarID: avatar, size: 96)
                            .overlay(alignment: .bottomTrailing) {
                                if selectedAvatarID == avatar {
                                    Circle()
                                        .stroke(.green, lineWidth: 3)
                                        .transition(.opacity)
                                    
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                        .background(.white, in: Circle())
                                        .transition(.scale)
                                        
                                }
                            }
                            .scaleEffect(selectedAvatarID == avatar ? 1.05 : 1)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
    }
}


#Preview {
    @Previewable @State var selectedAvatarID: String? = "avatar_01"

    AvatarPickerView(selectedAvatarID: $selectedAvatarID)
}
