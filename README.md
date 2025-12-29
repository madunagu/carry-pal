# CarryPall - Delivery Management System

A comprehensive mobile delivery app and web admin dashboard that combines dynamic parcel batching and route-first, parcel-second optimization.

## Features

### Mobile App (Flutter)
- **Onboarding & Authentication**: Simple login/signup with email or phone
- **Customer Features**:
  - View active deliveries and parcel status (batched vs pending)
  - Book new parcels with dynamic batching suggestions
  - Track parcels with detailed timeline
  - Mark urgent vs standard parcels
- **Driver Features**:
  - View current route with stops highlighted
  - See total parcels on route
  - Navigate through optimized route
  - Track delivery progress

### Web Admin Dashboard (Next.js/React)
- **Dashboard Overview**:
  - Total parcels today
  - Parcels pending batching
  - Driver availability and route status
  - Cost efficiency metrics (savings via batching)
- **Parcel Management**:
  - Table/list of all parcels
  - Filter by batchable, urgent, or assigned route
  - Search functionality
- **Route Optimization**:
  - Visual map showing driver routes
  - Each route highlights parcels assigned along it
  - Ability to simulate different batching options
- **Analytics & Metrics**:
  - Cost per batch
  - Delivery success rate
  - Driver performance
  - Weekly performance charts
  - Savings trends

## Design Guidelines

- **Color Palette**: Professional design with green/blue highlights for tracking/status
- **Status Colors**:
  - Pending: Yellow/Orange
  - Batched: Blue
  - In Transit: Purple
  - Delivered: Green
  - Delayed: Red
- **Mobile First**: Responsive design for both mobile and web
- **Modern Iconography**: Map pins, parcel boxes, routes
- **Clear Hierarchy**: Readable parcel lists, map labels, and timelines

## Project Structure

```
carry_pall/
├── lib/                          # Flutter mobile app
│   ├── models/                   # Data models
│   ├── screens/                  # App screens
│   ├── widgets/                  # Reusable components
│   ├── theme/                    # App theme
│   ├── data/                     # Mock data
│   └── main.dart                 # App entry point
├── admin-dashboard/              # React web admin dashboard
│   ├── app/                      # Next.js app directory
│   ├── components/               # React components
│   ├── data/                     # Mock data
│   └── package.json
└── README.md
```

## Getting Started

### Flutter Mobile App

1. Install Flutter dependencies:
```bash
cd carry_pall
flutter pub get
```

2. Run the app:
```bash
flutter run
```

### Web Admin Dashboard

1. Navigate to admin dashboard directory:
```bash
cd admin-dashboard
```

2. Install dependencies:
```bash
npm install
```

3. Run the development server:
```bash
npm run dev
```

4. Open [http://localhost:3000](http://localhost:3000) in your browser

## Mock Data

Both the mobile app and web dashboard include comprehensive mock data for:
- Parcels with various statuses
- Routes with multiple stops
- Batches with savings calculations
- Drivers and their availability

## Technologies Used

### Mobile App
- Flutter 3.2.6+
- Material Design 3
- Custom theme with professional color palette

### Web Dashboard
- Next.js 14
- React 18
- TypeScript
- Tailwind CSS
- Recharts for analytics
- Lucide React for icons

## Screens

### Mobile App Screens
1. **Onboarding Screen**: Welcome screen with login/signup options
2. **Login Screen**: Email or phone login
3. **Signup Screen**: User registration (Customer/Driver)
4. **Home Screen**: 
   - Customer: List of active deliveries
   - Driver: Current route overview
5. **Parcel Booking Screen**: Create new parcel with batching suggestions
6. **Parcel Details Screen**: Detailed parcel information with tracking timeline
7. **Route Preview Screen**: Map view with optimized route and stops

### Web Dashboard Screens
1. **Dashboard Overview**: Key metrics and recent activity
2. **Parcel Management**: Comprehensive parcel list with filters
3. **Route Optimization**: Visual route management with simulation
4. **Analytics**: Performance metrics and charts

## Future Enhancements

- Real-time GPS tracking integration
- Push notifications for batch confirmations
- Advanced route optimization algorithms
- Driver performance analytics
- Customer feedback system
- Integration with payment gateways

## License

This project is part of the CarryPall delivery management system.
