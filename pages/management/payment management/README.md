# Payment Types Management

This module provides a complete CRUD (Create, Read, Update, Delete) implementation for managing payment types in the restaurant POS system using Riverpod state management.

## Features

✅ **Complete CRUD Operations**
- Create new payment types
- Read/List all payment types
- Update existing payment types
- Delete payment types
- Toggle active/inactive status

✅ **Advanced Features**
- Real-time search and filtering
- Image upload for payment type icons
- Beautiful, modern UI with Material Design
- Form validation
- Error handling
- Loading states
- Optimistic updates

✅ **Payment Type Support**
The system supports 16 different payment types:
- Cash (0)
- Credit Card (1)
- Check (2)
- Account (3)
- Debit Card (4)
- Receipt (5)
- Gift Cards (6)
- Food Stamp (7)
- Coupons (8)
- Refunded (9)
- Credit Note (10)
- Loyalty Points (11)
- Confirm Request (12)
- Cash on Delivery (13)
- Online Payment (14)
- NONE (15)

## Architecture

### Model Layer
**File:** `lib/models/payment_type.dart`

Enhanced `PaymentType` model with all necessary fields:
- `paymentTypeId` - Unique identifier
- `name` - Payment type name
- `paymentType` - Type enum (0-15)
- `maxPaymentAmount` - Maximum payment limit
- `minPaymentAmount` - Minimum payment limit
- `chargePercentage` - Processing fee percentage
- `cardType` - Card type (VISA, MASTERCARD, etc.)
- `bankAccountId` - Associated bank account
- `photoBase64` - Payment type icon/image
- `isActive` - Active status
- `visible` - Visibility flag
- `endDay` - End of day flag
- `useSignature` - Signature requirement
- `showSignature` - Show signature flag
- `sort` - Display order
- `keyCode` - Keyboard shortcut
- `description` - Additional description
- `paymentCode` - Payment code
- And more...

### Repository Layer
**File:** `lib/repositories/payments/payment_types_repository.dart`

Provides data access methods:
- `getPaymentTypes()` - Fetch all payment types
- `getPaymentTypeById(id)` - Fetch single payment type
- `createPaymentType(body)` - Create new payment type
- `updatePaymentType(body)` - Update existing payment type
- `deletePaymentType(id)` - Delete payment type
- `toggleActiveStatus(id, isActive)` - Toggle active status

### State Management Layer
**File:** `lib/controllers/payments/payment_types_provider.dart`

Riverpod AsyncNotifier implementation:
- `paymentTypesProvider` - Main provider for payment types list
- `selectedPaymentTypeProvider` - Tracks currently selected payment type
- Real-time search filtering
- Automatic data refresh after mutations
- Error handling and loading states

### UI Layer

#### Payment Types List Page
**File:** `lib/pages/management/payment management/payment_types_page.dart`

Features:
- Beautiful card-based list view
- Search functionality
- Color-coded payment type icons
- Active/Inactive status badges
- Quick actions menu (Edit, Toggle, Delete)
- Pull-to-refresh
- Empty state handling
- Error state with retry

#### Add/Edit Payment Type Page
**File:** `lib/pages/management/payment management/add_or_edit_payment_type.dart`

Features:
- Comprehensive form with validation
- Payment type dropdown with icons
- Image picker for payment type icon
- Numeric input for limits and charges
- Toggle switches for boolean options
- Organized in sections:
  - Basic Information
  - Payment Limits
  - Card Details (for card types)
  - Additional Settings
  - Payment Type Image
  - Options (toggles)
- Real-time validation
- Loading states during submission

## Usage

### Accessing Payment Types Management

The Payment Types management page is accessible from the main management page:

```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const PaymentTypesPage()),
);
```

### Using the Provider

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/controllers/payments/payment_types_provider.dart';

class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentTypesAsync = ref.watch(paymentTypesProvider);
    
    return paymentTypesAsync.when(
      data: (paymentTypes) {
        // Display payment types
        return ListView.builder(
          itemCount: paymentTypes.length,
          itemBuilder: (context, index) {
            final paymentType = paymentTypes[index];
            return ListTile(
              title: Text(paymentType.name),
              subtitle: Text(paymentType.paymentTypeEnum.label),
            );
          },
        );
      },
      loading: () => CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }
}
```

### Creating a Payment Type

```dart
final notifier = ref.read(paymentTypesProvider.notifier);

final result = await notifier.createPaymentType({
  'name': 'Credit Card',
  'paymentType': 1,
  'maxPaymentAmount': 10000.0,
  'minPaymentAmount': 0.0,
  'chargePercentage': 2.5,
  'cardType': 'VISA',
  'isActive': true,
  'visible': true,
  'endDay': true,
  'sort': 1,
});

if (result['isSuccessful'] == true) {
  // Success
}
```

### Updating a Payment Type

```dart
final notifier = ref.read(paymentTypesProvider.notifier);

final result = await notifier.updatePaymentType({
  'paymentTypeId': 'existing-id',
  'name': 'Updated Name',
  'paymentType': 1,
  // ... other fields
});
```

### Deleting a Payment Type

```dart
final notifier = ref.read(paymentTypesProvider.notifier);

final result = await notifier.deletePaymentType('payment-type-id');
```

### Searching Payment Types

```dart
final notifier = ref.read(paymentTypesProvider.notifier);

notifier.setSearch('credit'); // Filter by search term
```

## API Endpoints

The repository expects the following API endpoints:

- `GET /payment-type/GetAll?showPicture=true` - Get all payment types
- `GET /payment-type/GetById?paymentTypeId={id}` - Get single payment type
- `POST /payment-type/create` - Create payment type
- `PUT /payment-type/update` - Update payment type
- `POST /payment-type/delete` - Delete payment type (body: `{id: string}`)
- `POST /payment-type/toggle-status` - Toggle status (body: `{paymentTypeId: string, isActive: bool}`)

## Data Structure

Sample payment type data:
```json
{
  "paymentTypeId": "da2fdc49-2d58-4d93-a196-5ce124b933e7",
  "name": "Tarjeta de crédito",
  "paymentType": 1,
  "maxPaymentAmount": 10000.0,
  "minPaymentAmount": 0.0,
  "chargePercentage": 2.5,
  "cardType": "VISA",
  "bankAccountId": "00000000-0000-0000-0000-000000000000",
  "photo": "/9j/4AAQSkZJRg...",
  "endDay": true,
  "visible": true,
  "isActive": true,
  "useSignature": false,
  "sort": 1,
  "showSignature": false,
  "keyCode": 0,
  "keyCodeText": null,
  "description": null,
  "paymentCode": null,
  "ecommercePaymentCodeType": null,
  "transactionEmployeeId": null,
  "branchId": null,
  "companyId": null,
  "customFields": {}
}
```

## Styling

The UI follows Material Design principles with:
- Card-based layouts
- Color-coded icons based on payment type
- Consistent spacing and padding
- Responsive design
- Smooth animations and transitions
- Clean, modern aesthetic

## Dependencies

Required packages:
- `flutter_riverpod` - State management
- `flutter_locales` - Localization
- `image_picker` - Image selection
- Custom packages already in the project

## Notes

- All optional fields (like `bankAccountId`, `description`, etc.) are handled gracefully
- Empty GUIDs (`00000000-0000-0000-0000-000000000000`) are treated as null
- Images are stored as base64 strings
- The module integrates seamlessly with the existing POS system
- All CRUD operations refresh the data automatically
- Error handling is built-in at every level

## Testing

To test the implementation:
1. Navigate to Management → Payment Types
2. Create a new payment type
3. Edit an existing payment type
4. Search for payment types
5. Toggle active/inactive status
6. Delete a payment type

---

**Last Updated:** October 9, 2025  
**Version:** 1.0.0  
**Author:** CIZARO Development Team

