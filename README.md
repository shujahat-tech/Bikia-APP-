# Bikia App - ESP32 Fingerprint Management

A complete Flutter application for managing ESP32 fingerprint devices with a modern, attractive UI.

## Features

### 🔐 Authentication
- **Login Screen**: Secure authentication with ESP32 device
- **Token Management**: Automatic token storage and management
- **Session Handling**: Persistent login sessions

### 👆 Fingerprint Management
- **View Fingerprints**: List all registered fingerprints from ESP32
- **Add Fingerprint**: Register new fingerprints with custom names
- **Delete Fingerprint**: Remove fingerprints with confirmation
- **Real-time Updates**: Automatic list refresh after changes

### 🔒 Security
- **Change Password**: Update device password with validation
- **Factory Reset**: Reset device to factory settings
- **Secure Storage**: Token stored securely using SharedPreferences

### 🎨 Modern UI
- **Gradient Backgrounds**: Beautiful gradient designs throughout
- **Rounded Components**: Modern rounded buttons and input fields
- **Loading Indicators**: Visual feedback for all API operations
- **Responsive Design**: Optimized for mobile screens
- **Icons**: Intuitive icons for all actions

## ESP32 API Integration

The app integrates with ESP32 fingerprint device using the following endpoints:

### Base URL
```
http://192.168.4.1
```

### API Endpoints

1. **Login**
   - `POST /login`
   - Body: `{"username": "<username>", "password": "<password>"}`
   - Response: `{"token": "<generated_token>"}`

2. **List Fingerprints**
   - `GET /list`
   - Headers: `Authorization: Bearer <token>`
   - Response: `[{"id":1,"name":"Finger 1"}, {"id":2,"name":"Finger 2"}]`

3. **Add Fingerprint**
   - `POST /add`
   - Headers: `Authorization: Bearer <token>`
   - Body: `{"name": "<finger_name>"}`
   - Response: `{"status": "success","message": "Finger added successfully","id": 1}`

4. **Delete Fingerprint**
   - `POST /delete`
   - Headers: `Authorization: Bearer <token>`
   - Body: `{"id": 1}`
   - Response: `{"status":"success","message":"Deleted","id":1}`

5. **Change Password**
   - `POST /changepassword`
   - Headers: `Authorization: Bearer <token>`
   - Body: `{"oldpassword": "admin", "newpassword": "newpass"}`
   - Response: `{"status": "Password changed"}`

6. **Factory Reset**
   - `POST /reset`
   - Headers: `Authorization: Bearer <token>`
   - Response: `{"status": "Factory Reset Done"}`

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/
│   ├── user.dart                     # User data model
│   ├── fingerprint.dart              # Fingerprint data model
│   └── api_models.dart               # API request/response models
├── services/
│   └── api_service.dart              # ESP32 API integration service
└── screens/
    ├── login_screen.dart             # Authentication screen
    ├── home_screen.dart              # Main dashboard
    ├── fingerprint_management_screen.dart  # Fingerprint CRUD operations
    └── change_password_screen.dart  # Password change functionality
```

## Dependencies

- `flutter`: SDK
- `http`: HTTP requests for API calls
- `shared_preferences`: Token storage
- `local_auth`: Biometric features (for future enhancements)
- `uuid`: UUID generation for fingerprint IDs

## Getting Started

1. **Install Dependencies**
   ```bash
   flutter pub get
   ```

2. **Connect to ESP32**
   - Ensure your ESP32 is running in hotspot mode
   - Default IP: `192.168.4.1`
   - Update the base URL in `lib/services/api_service.dart` if using different IP

3. **Run the App**
   ```bash
   flutter run
   ```

## Usage

1. **Login**: Enter your ESP32 device credentials
2. **Home**: Access all device management features
3. **Manage Fingerprints**: Add, view, and delete fingerprints
4. **Change Password**: Update device password
5. **Factory Reset**: Reset device to factory settings (use with caution)

## Security Notes

- Tokens are stored securely using SharedPreferences
- All API calls include proper authentication headers
- Password validation ensures strong passwords
- Factory reset requires explicit confirmation

## Customization

- **Base URL**: Update `baseUrl` in `ApiService` class
- **UI Colors**: Modify gradient colors in screen files
- **API Timeout**: Adjust timeout duration in `ApiService`
- **Validation Rules**: Customize password requirements

## Troubleshooting

- **Connection Issues**: Verify ESP32 IP address and network connectivity
- **Authentication Errors**: Check device credentials
- **API Errors**: Review ESP32 device logs for debugging

## Future Enhancements

- Biometric authentication for app access
- Offline mode support
- Multiple device management
- Advanced fingerprint analytics
- Cloud synchronization

---

**Built with Flutter** ❤️ for ESP32 fingerprint device management