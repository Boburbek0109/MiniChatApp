//
//  ChatListRow.swift
//  MiniChatApp
//
//  Created by Bobur Sobirjanov on 6/27/26.
//

import SwiftUI

struct ChatListRow: View {
    
    let user: AppUser
    let chat: ChatModel
    
    let currentUserId: String
    
    private var unreadCount: Int {
        chat.unreadCounts(for: currentUserId)
    }
    
    var body: some View {
        VStack{
            NavigationLink{
                ChatView(receiver: user)
            } label: {
                HStack(spacing: 16) {
                    if let avatarID = user.avatarID {
                        AvatarView(avatarID: avatarID, size: 52)
                    } else if let avatarURL = user.avatarURL,
                       let url = URL(string: avatarURL) {
                    
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 52, height: 52)
                    .clipShape(Circle())
                } else {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 52))
                        .frame(width: 52, height: 52)
                }
                    
                    VStack(alignment: .leading) {
                        Text(user.username.isEmpty ? "User" : user.username)
                            .font(.system(size: 16, weight: .bold))
                        
                        Text(chat.lastMessage)
                            .font(.system(size: 14))
                            .foregroundStyle(Color(.lightGray))
                            .lineLimit(2)
                            .truncationMode(.tail)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    
                    VStack(alignment: .trailing, spacing: 4){
                        Text(formattedDate)
                            .font(.system(size: 8, weight: .semibold))
                        
                        if unreadCount > 0{
                            Text(String(unreadCount))
                                .frame(width: 24, height: 24)
                                .foregroundStyle(.white)
                                .background(Circle().fill(.indigo))
                        }
                    }
                }
            }
            Divider()
                .padding(.vertical, 8)
        }
        .padding(.horizontal)
    }
    
    private var formattedDate: String{
        chat.updatedAt.formatted(
            .relative(
                presentation: .numeric,
                unitsStyle: .abbreviated
            )
        )
    }
}
