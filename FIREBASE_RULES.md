# MiniChatApp Firebase security rules

[firestore.rules](firestore.rules) covers profiles, chats, and messages.
[storage.rules](storage.rules) covers profile photos uploaded to Cloud Storage.
The app uses Firebase Authentication for both services. A Git commit does not
deploy rules. Each service has its own Rules editor and deployment history.

## Profiles and avatars

| Path | Who can read | Who can write |
| --- | --- | --- |
| `users/{uid}` | Any signed-in user | Only the owner, with a matching UID on create and update |
| `users/{uid}/private/profile` | Only the owner | Only the owner can create and update |
| `profile_images/{uid}.jpg` in Storage | Any signed-in user through the SDK | Only the owner |

Public profiles allow `uid`, `username`, `bio`, `avatarURL`, `avatarID`,
`visibleEmail`, and `visibleBirthDate`. The app stores the birthday and
visibility preferences in the private document. It copies email and birthday
to the public fields only when the user opts in. Review legacy public records
separately. Updating rules does not remove fields from existing documents.

The app bundles 20 avatars in its asset catalog. Firestore stores the chosen
name in `avatarID`. Profiles without this field remain valid. If present, the
value must be a string from `avatar_01` through `avatar_20`. To clear it, omit
the key when replacing a document or delete the field in a partial update.
An explicit null is invalid. Keep the picker, asset catalog, and
`isValidAvatarID` in sync when adding more avatars.

The app still reads legacy `avatarURL` values. Gallery uploads are disabled.
The Storage rules allow JPEG uploads larger than zero bytes and at most
5 MiB, and let the owner delete their file. The MIME check uses metadata
provided by the client. Treat tokenized download URLs as shareable links.

## Chats and messages

- A chat has two distinct participant UIDs. Its ID combines them with an
  underscore. Only participants may read and update it. Updates must preserve
  the participant set and document ID. Clients cannot delete chats.
- A message must contain exactly `chatId`, `senderId`, `receiverId`,
  `messages`, and `createdAt`. The sender must match the authenticated user,
  the receiver must be the other participant, and the text must be nonempty.
  The app trims whitespace and writes a server timestamp.
- Sending writes the chat and message in a single batch. The rules use
  `getAfter()` to check membership even for the first message in a new chat.
  Participants may read messages. Only the author can delete their message
  while still a participant. Clients cannot edit messages.
- The client maintains the chat summary and per-user unread counters.
  The rules do not verify every summary or counter change against a message.
  Deleting a message does not automatically update the summary.

## Verification checklist

Use the Rules Playground or the Firebase Emulator Suite for denied writes.
Use the emulator for batched writes. The Swift unit tests do not exercise
Firebase security rules.

1. As the owner, save a profile without `avatarID`, then with `avatar_01`
   and `avatar_20`. Confirm that another signed-in account can read the public
   profile but cannot change it or read the private document.
2. Expect rejection for `avatar_00`, `avatar_21`, `avatar_1`, null, numbers,
   extra public fields, a mismatched UID, and signed-out writes.
3. Confirm that toggling birthday and email visibility preserves the avatar
   and removes hidden values from the public document.
4. Send a first message and a reply from separate accounts. Check unread
   counters and mark the conversation as read. Deny access to a third user.
5. Reject participant changes, duplicate UIDs, forged senders or receivers,
   extra message fields, empty text, client-chosen timestamps, and edits.
6. When testing Storage, allow an owner's 100 KB JPEG. Reject another user's
   path, a 6 MiB file, a text file, and anonymous writes.

## Deployment

Compare the current published version with the local file before publishing.
For an avatar ID change, publish only the Firestore rules. Keep the last
known working version available for rollback. After deployment, save an
avatar in MiniChat, reopen the profile, and verify it from another account.

[Firebase rules deployment guide](https://firebase.google.com/docs/rules/manage-deploy)
· [Field restrictions](https://firebase.google.com/docs/firestore/security/rules-fields)
· [Rules testing](https://firebase.google.com/docs/rules/unit-tests)
