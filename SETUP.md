# CarryPall Setup Guide

## Quick Start

### Flutter Mobile App

1. **Install Flutter** (if not already installed):
   - Visit https://flutter.dev/docs/get-started/install
   - Follow platform-specific instructions

2. **Get Dependencies**:
   ```bash
   cd carry_pall
   flutter pub get
   ```

3. **Run the App**:
   ```bash
   flutter run
   ```
   - For iOS: `flutter run -d ios`
   - For Android: `flutter run -d android`
   - For Web: `flutter run -d chrome`

### Web Admin Dashboard

1. **Install Node.js** (v18 or higher):
   - Visit https://nodejs.org/

2. **Install Dependencies**:
   ```bash
   cd admin-dashboard
   npm install
   ```

3. **Run Development Server**:
   ```bash
   npm run dev
   ```

4. **Open Browser**:
   - Navigate to http://localhost:3000

## Testing the Apps

### Mobile App

1. **Onboarding**: Start at the welcome screen
2. **Login/Signup**: 
   - Use any email/phone (mock authentication)
   - Select Customer or Driver during signup
3. **Customer Flow**:
   - View active deliveries
   - Book new parcels
   - See batching suggestions
   - Track parcel status
4. **Driver Flow**:
   - View current route
   - See route stops and parcels
   - Navigate route preview

### Admin Dashboard

1. **Dashboard Overview**: View key metrics and activity
2. **Parcel Management**: 
   - Filter by status (all, batchable, urgent, assigned)
   - Search parcels
   - View parcel details
3. **Route Optimization**:
   - View active routes
   - See route visualization
   - Simulate batching options
4. **Analytics**:
   - View performance charts
   - Check driver efficiency
   - Monitor savings trends

## Project Structure

```
carry_pall/
├── lib/
│   ├── models/          # Data models (Parcel, Route, Batch, User)
│   ├── screens/         # All app screens
│   ├── widgets/         # Reusable components
│   ├── theme/           # App theme and colors
│   ├── data/            # Mock data
│   └── main.dart        # Entry point
├── admin-dashboard/
│   ├── app/             # Next.js app directory
│   ├── components/      # React components
│   ├── data/            # Mock data
│   └── package.json
└── README.md
```

## Features Implemented

### Mobile App
✅ Onboarding/Login/Signup screens
✅ Customer home screen with parcel list
✅ Driver home screen with route overview
✅ Parcel booking with batching suggestions
✅ Parcel details with tracking timeline
✅ Route preview with stops
✅ Status badges and color coding
✅ Mock data for testing

### Admin Dashboard
✅ Dashboard overview with metrics
✅ Parcel management with filters
✅ Route optimization visualization
✅ Analytics with charts
✅ Cost efficiency tracking
✅ Driver status monitoring
✅ Mock data for testing

## Design System

### Colors
- **Primary Green**: `#10B981` (success, active states)
- **Primary Blue**: `#3B82F6` (info, batched status)
- **Status Colors**:
  - Pending: `#F59E0B` (yellow/orange)
  - Batched: `#3B82F6` (blue)
  - In Transit: `#8B5CF6` (purple)
  - Delivered: `#10B981` (green)
  - Delayed: `#EF4444` (red)

### Typography
- Clear hierarchy with proper font weights
- Readable sizes for mobile and desktop
- Consistent spacing

## Next Steps

1. **Connect to Backend**: Replace mock data with API calls
2. **Add Real Maps**: Integrate Google Maps or Mapbox
3. **Push Notifications**: Implement for batch confirmations
4. **Authentication**: Add real auth system
5. **Payment Integration**: Add payment processing
6. **Real-time Updates**: WebSocket for live tracking

## Troubleshooting

### Flutter Issues
- Run `flutter doctor` to check setup
- Clear build: `flutter clean && flutter pub get`
- Check device connection: `flutter devices`

### Next.js Issues
- Clear cache: `rm -rf .next node_modules && npm install`
- Check Node version: `node --version` (should be 18+)
- Port conflict: Change port in `package.json` scripts

## Support

For issues or questions, refer to the main README.md file.

