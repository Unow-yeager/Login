# Firestore Database Schema - Project OG

## Collections Structure

### 1. `users` Collection

Stores all user profiles.

**Document ID:** `uid` (Firebase Auth UID)

**Fields:**

```json
{
  "uid": "string",
  "name": "string",
  "email": "string",
  "phone": "string",
  "role": "public | admin",
  "userId": "string (e.g., OG-USER-0001)",
  "profileImage": "string (URL)",
  "district": "string",
  "documentUrl": "string (URL)",
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  "isEmailVerified": "boolean",
  "isPhoneVerified": "boolean",
  "isDocumentVerified": "boolean"
}
```

**Indexes:**

- `role` (ascending)
- `createdAt` (descending)
- `userId` (ascending) - unique

**Security Rules:**

```
allow read: if request.auth.uid == uid;
allow create: if request.auth.uid == uid;
allow update: if request.auth.uid == uid;
allow delete: if false;
```

---

### 2. `roles` Collection

Stores role definitions and permissions.

**Document ID:** Auto-generated

**Fields:**

```json
{
  "roleId": "string (public | admin)",
  "displayName": "string",
  "description": "string",
  "permissions": ["string"],
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

**Example Documents:**

**Document: public**

```json
{
  "roleId": "public",
  "displayName": "Public User",
  "description": "Regular user with public features access",
  "permissions": ["view_forums", "create_posts", "join_events", "view_profile"],
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

**Document: admin**

```json
{
  "roleId": "admin",
  "displayName": "Admin",
  "description": "Administrator with full platform access",
  "permissions": [
    "manage_users",
    "moderate_content",
    "view_logs",
    "manage_roles",
    "manage_appeals",
    "view_analytics"
  ],
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

**Security Rules:**

```
allow read: if isAdmin();
allow write: if isAdmin();
```

---

### 3. `documents` Subcollection

Stores user-uploaded documents.

**Path:** `users/{uid}/documents/{documentId}`

**Fields:**

```json
{
  "documentId": "string",
  "userId": "string (UID)",
  "documentType": "aadhaar | voter_id | passport | license",
  "documentUrl": "string (Firebase Storage URL)",
  "fileName": "string",
  "fileSize": "number (bytes)",
  "uploadedAt": "timestamp",
  "isVerified": "boolean",
  "verifiedAt": "timestamp | null",
  "verifiedBy": "string (Admin UID) | null",
  "status": "pending | verified | rejected",
  "rejectionReason": "string | null"
}
```

**Indexes:**

- `uploadedAt` (descending)
- `status` (ascending)
- `isVerified` (ascending)

---

### 4. `appeals` Collection

Stores user appeals and complaints.

**Document ID:** Auto-generated

**Fields:**

```json
{
  "appealId": "string",
  "userId": "string (UID of appealer)",
  "title": "string",
  "description": "string",
  "category": "account | document | content | other",
  "status": "open | in_review | resolved | closed",
  "priority": "low | medium | high",
  "attachments": ["string (URLs)"],
  "createdAt": "timestamp",
  "updatedAt": "timestamp",
  "resolvedAt": "timestamp | null",
  "resolvedBy": "string (Admin UID) | null",
  "resolution": "string | null",
  "comments": {
    "userId": "string",
    "text": "string",
    "createdAt": "timestamp"
  }
}
```

**Indexes:**

- `userId` (ascending)
- `status` (ascending)
- `createdAt` (descending)
- `priority` (ascending)

**Security Rules:**

```
allow create: if request.auth.uid != null;
allow read: if request.auth.uid == resource.data.userId || isAdmin();
allow update: if isAdmin();
allow delete: if isAdmin();
```

---

## Data Relationships

```
users (uid)
├── documents/
│   ├── aadhaar_document
│   ├── voter_id_document
│   └── passport_document
└── appeals/ (reference userId)
```

---

## Firestore Query Examples

### Get all users

```dart
await firestore.collection('users').get();
```

### Get user by UID

```dart
await firestore.collection('users').doc(uid).get();
```

### Get all admins

```dart
await firestore
    .collection('users')
    .where('role', isEqualTo: 'admin')
    .get();
```

### Get user's documents

```dart
await firestore
    .collection('users')
    .doc(uid)
    .collection('documents')
    .get();
```

### Get open appeals

```dart
await firestore
    .collection('appeals')
    .where('status', isEqualTo: 'open')
    .orderBy('createdAt', descending: true)
    .get();
```

### Get user's appeals

```dart
await firestore
    .collection('appeals')
    .where('userId', isEqualTo: uid)
    .get();
```

---

## Best Practices

1. **Always use UIDs as Document IDs** for user documents
2. **Index frequently queried fields**
3. **Use subcollections** for large nested data
4. **Denormalize data** sparingly to avoid inconsistencies
5. **Use transaction** for multi-document updates
6. **Implement proper cleanup** for deleted user data
7. **Monitor database size** and optimize queries
8. **Use Firestore emulator** for local development

---

## Initial Setup Script

Run these operations to initialize the database:

```dart
// Create roles collection
await firestore.collection('roles').doc('public').set({
  'roleId': 'public',
  'displayName': 'Public User',
  'description': 'Regular user with public features access',
  'permissions': [
    'view_forums',
    'create_posts',
    'join_events',
    'view_profile'
  ],
  'createdAt': Timestamp.now(),
});

await firestore.collection('roles').doc('admin').set({
  'roleId': 'admin',
  'displayName': 'Admin',
  'description': 'Administrator with full platform access',
  'permissions': [
    'manage_users',
    'moderate_content',
    'view_logs',
    'manage_roles',
    'manage_appeals',
    'view_analytics'
  ],
  'createdAt': Timestamp.now(),
});
```
