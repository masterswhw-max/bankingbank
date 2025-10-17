# EZ Bank - Login Credentials

## Available Users (14 Total)

All users have full banking functionality with persistent balances and transaction history.

### 1. John Doe
- **Username**: `johndoe`
- **Password**: `Password1`
- **Balance**: $12,450.32 (Checking: $8,230.32, Savings: $4,220.00)

### 2. Jane Smith
- **Username**: `janesmith`
- **Password**: `SecurePass2`
- **Balance**: $24,651.25 (Checking: $15,750.80, Savings: $8,900.45)

### 3. Mike Johnson
- **Username**: `mikejohnson`
- **Password**: `MyPass123`
- **Balance**: $5,270.45 (Checking: $3,420.15, Savings: $1,850.30)

### 4. Sarah Wilson
- **Username**: `sarahwilson`
- **Password**: `StrongPass4`
- **Balance**: $71,001.65 (Checking: $25,680.90, Savings: $45,320.75)

### 5. David Brown
- **Username**: `davidbrown`
- **Password**: `Password5`
- **Balance**: $20,541.25 (Checking: $12,890.40, Savings: $7,650.85)

### 6. Emily Davis
- **Username**: `emilydavis`
- **Password**: `SecureBank6`
- **Balance**: $31,090.85 (Checking: $18,750.60, Savings: $12,340.25)

### 7. Alex Miller
- **Username**: `alexmiller`
- **Password**: `MySecure7`
- **Balance**: $9,991.25 (Checking: $6,780.45, Savings: $3,210.80)

### 8. Lisa Garcia
- **Username**: `lisagarcia`
- **Password**: `BankPass8`
- **Balance**: $111,071.05 (Checking: $42,150.75, Savings: $68,920.30)

### 9. Tom Wilson
- **Username**: `tomwilson`
- **Password**: `EzBank123`
- **Balance**: $15,220.95 (Checking: $9,540.20, Savings: $5,680.75)

### 10. Maria Lopez
- **Username**: `marialopez`
- **Password**: `Banking456`
- **Balance**: $24,090.95 (Checking: $14,250.75, Savings: $9,840.20)

### 11. Robert Chen
- **Username**: `robertchen`
- **Password**: `SecureBank9`
- **Balance**: $50,931.00 (Checking: $32,180.40, Savings: $18,750.60)

### 12. Jennifer Taylor
- **Username**: `jennifertaylor`
- **Password**: `MyBank2024`
- **Balance**: $12,211.05 (Checking: $7,890.25, Savings: $4,320.80)

### 13. Kevin White
- **Username**: `kevinwhite`
- **Password**: `EzSecure10`
- **Balance**: $64,121.05 (Checking: $28,450.90, Savings: $35,670.15)

### 14. Amanda Green
- **Username**: `amandagreen`
- **Password**: `BankPass11`
- **Balance**: $18,101.05 (Checking: $11,680.35, Savings: $6,420.70)

## Features Available for All Users

✅ **Account Management**
- View account balance and details
- Personal information display
- Account type and member since date

✅ **Transaction Management**
- Fund transfers between users
- Bill payments (electricity, water, internet, gas, phone, cable TV)
- Transaction history with persistent storage
- Real-time balance updates

✅ **Security Features**
- Secure login with username/password
- Session management with 5-minute timeout
- Data persistence across login/logout cycles

✅ **User Interface**
- Responsive design for mobile and desktop
- Dark/light theme support
- Intuitive navigation with bottom tabs

## Database Storage

All user data is stored locally using SharedPreferences with JSON format for:
- User credentials and personal information
- Account balances (checking, savings, total)
- Complete transaction history per user
- Session management

## Quick Test Instructions

1. Login with any username/password combination above
2. Perform transfers or bill payments
3. Logout and login again
4. Verify balance and transaction history persist
5. Switch between different users to test isolation