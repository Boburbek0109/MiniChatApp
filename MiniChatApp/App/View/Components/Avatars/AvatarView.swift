//
//  AvatarView.swift
//  MiniChatApp
//
//  Created by Bobur Sobirjanov on 12/30/26.
//

import SwiftUI

struct AvatarView: View {
    
    let avatarID: String?
    let size: CGFloat
    
    var body: some View {
        Group {
            if let avatarID {
                Image(avatarID)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .foregroundStyle(.gray)
            }
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
    }
}
