# Authentication System Development Plan
## Email-Based Registration & Code-Based Login (Passwordless)

---

## 📋 Overview

This document outlines the complete plan for implementing a passwordless authentication system where:
- Users register with their email address
- Login codes are sent via email
- No passwords are stored or used
- Every login requires a fresh code

---

## 🗂️ Phase 1: Database Schema Updates

### 1.1 Create LoginCode Model
**Purpose**: Store temporary login codes with expiration

**Schema Changes** (`prisma/schema.prisma`):
```prisma
model LoginCode {
  id        String   @id @default(uuid())
  email     String   @db.VarChar(100)
  code      String   @db.VarChar(6)  // 6-digit code
  expiresAt DateTime
  used      Boolean  @default(false)
  createdAt DateTime @default(now())
  
  user User @relation(fields: [email], references: [email], onDelete: Cascade)
  
  @@index([email, used])
  @@index([code, used])
  @@map("login_code")
}
```

**Update User Model**:
- Add relation to LoginCode
- Consider adding `emailVerified` field if needed

### 1.2 Migration Steps
1. Update `schema.prisma` with LoginCode model
2. Run `npm run prisma:migrate:dev` to create migration
3. Verify migration in database

---

## 📦 Phase 2: Dependencies & Configuration

### 2.1 Required NPM Packages
```json
{
  "dependencies": {
    "@prisma/client": "^5.19.0",
    "express": "^4.21.2",
    "nodemailer": "^6.9.8",           // Email sending
    "dotenv": "^16.3.1",               // Environment variables
    "cors": "^2.8.5",                  // CORS support
    "express-rate-limit": "^7.1.5",    // Rate limiting
    "jsonwebtoken": "^9.0.2",          // JWT for sessions (optional)
    "bcryptjs": "^2.4.3"               // Code hashing (optional, for extra security)
  }
}
```

### 2.2 Environment Variables (`.env`)
```env
# Database
DATABASE_URL="postgresql://postgres:password@localhost:5432/piwko_dev"

# Email Configuration (using SMTP)
EMAIL_HOST="smtp.gmail.com"           # or your email provider
EMAIL_PORT=587
EMAIL_SECURE=false                     # true for 465, false for 587
EMAIL_USER="your-email@gmail.com"
EMAIL_PASS="your-app-password"         # App-specific password, not regular password

# JWT Secret (for session tokens)
JWT_SECRET="your-super-secret-key-change-in-production"

# Code Configuration
LOGIN_CODE_EXPIRY_MINUTES=10          # Code validity period
LOGIN_CODE_LENGTH=6                    # Code length (6 digits)

# Server
PORT=3000
NODE_ENV=development
```

---

## 🔧 Phase 3: Core Services

### 3.1 Email Service (`services/emailService.js`)
**Responsibilities**:
- Configure Nodemailer transporter
- Send login codes via email
- Handle email templates
- Error handling for email failures

**Key Functions**:
- `sendLoginCode(email, code)` - Send code to user
- `sendWelcomeEmail(email, name)` - Welcome email on registration
- `validateEmailFormat(email)` - Basic email validation

### 3.2 Code Generation Service (`services/codeService.js`)
**Responsibilities**:
- Generate secure random codes
- Validate code format
- Check code expiration
- Handle code cleanup (expired codes)

**Key Functions**:
- `generateCode(length)` - Generate random numeric code
- `isCodeExpired(expiresAt)` - Check if code is still valid
- `cleanupExpiredCodes()` - Remove old codes (can be scheduled)

### 3.3 Authentication Service (`services/authService.js`)
**Responsibilities**:
- User registration logic
- Code verification
- Session/token management
- Rate limiting coordination

**Key Functions**:
- `registerUser(email, name, surname)` - Create new user
- `verifyLoginCode(email, code)` - Verify code and mark as used
- `generateSessionToken(user)` - Create JWT or session token
- `checkRateLimit(email)` - Prevent abuse

---

## 🛣️ Phase 4: API Endpoints

### 4.1 Registration Endpoint
**POST** `/api/auth/register`

**Request Body**:
```json
{
  "email": "user@example.com",
  "name": "John",
  "surname": "Doe"
}
```

**Response** (Success - 201):
```json
{
  "success": true,
  "message": "Registration code sent to your email",
  "email": "user@example.com"
}
```

**Response** (Error - 400):
```json
{
  "success": false,
  "error": "Email already registered" // or "Invalid email format"
}
```

**Logic Flow**:
1. Validate email format
2. Check if user already exists
3. If new: Create user with `verified: false`
4. Generate 6-digit code
5. Store code in LoginCode table (expires in 10 minutes)
6. Send code via email
7. Return success response

### 4.2 Request Login Code Endpoint
**POST** `/api/auth/request-code`

**Request Body**:
```json
{
  "email": "user@example.com"
}
```

**Response** (Success - 200):
```json
{
  "success": true,
  "message": "Login code sent to your email"
}
```

**Response** (Error - 404):
```json
{
  "success": false,
  "error": "Email not registered"
}
```

**Logic Flow**:
1. Validate email format
2. Check if user exists
3. Generate new code
4. Invalidate previous unused codes for this email
5. Store new code with expiration
6. Send code via email
7. Return success response

### 4.3 Verify Login Code Endpoint
**POST** `/api/auth/verify-code`

**Request Body**:
```json
{
  "email": "user@example.com",
  "code": "123456"
}
```

**Response** (Success - 200):
```json
{
  "success": true,
  "message": "Login successful",
  "token": "jwt-token-here",
  "user": {
    "email": "user@example.com",
    "name": "John",
    "surname": "Doe"
  }
}
```

**Response** (Error - 400):
```json
{
  "success": false,
  "error": "Invalid or expired code"
}
```

**Logic Flow**:
1. Validate email and code format
2. Find valid (unused, not expired) code for email
3. Compare provided code with stored code
4. If valid:
   - Mark code as used
   - Update user `verified: true` (if first time)
   - Generate JWT token
   - Return token and user data
5. If invalid: Return error

### 4.4 Check Email Status Endpoint (Optional)
**GET** `/api/auth/check-email?email=user@example.com`

**Response**:
```json
{
  "registered": true,
  "verified": true
}
```

---

## 🔒 Phase 5: Security & Rate Limiting

### 5.1 Rate Limiting Strategy
**Purpose**: Prevent abuse and email spam

**Implementation**:
- Use `express-rate-limit` middleware
- Limit code requests per email: **3 requests per 15 minutes**
- Limit code verification attempts: **5 attempts per 15 minutes**
- Limit registration attempts: **2 per hour per IP**

**Rate Limit Rules**:
```javascript
// Per email rate limits
const codeRequestLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 3, // 3 requests per window
  keyGenerator: (req) => req.body.email,
  message: "Too many code requests. Please wait before requesting again."
});

// Per IP rate limits
const registrationLimiter = rateLimit({
  windowMs: 60 * 60 * 1000, // 1 hour
  max: 2,
  message: "Too many registration attempts. Please try again later."
});
```

### 5.2 Code Security
- **Code Length**: 6 digits (1,000,000 combinations)
- **Expiration**: 10 minutes
- **Single Use**: Codes marked as `used` after successful verification
- **Cleanup**: Expired codes can be periodically deleted
- **Case Insensitive**: Store codes in consistent format

### 5.3 Email Validation
- Validate email format (regex)
- Check for disposable email domains (optional)
- Verify email domain exists (optional, can be slow)

### 5.4 Error Messages
- **Generic errors** for security (don't reveal if email exists)
- For registration: "If this email is registered, a code has been sent"
- For login: "If this email is registered, a code has been sent"

---

## 📁 Phase 6: Project Structure

```
backend/
├── index.js                    # Main server file
├── package.json
├── .env                        # Environment variables (gitignored)
├── prisma/
│   ├── schema.prisma          # Database schema
│   └── seed.js
├── services/
│   ├── emailService.js        # Email sending logic
│   ├── codeService.js         # Code generation & validation
│   └── authService.js         # Authentication logic
├── routes/
│   └── authRoutes.js          # Authentication endpoints
├── middleware/
│   ├── rateLimiter.js         # Rate limiting config
│   ├── errorHandler.js        # Error handling middleware
│   └── authMiddleware.js      # JWT verification (for protected routes)
└── utils/
    ├── validation.js          # Input validation helpers
    └── constants.js           # Constants (code length, expiry, etc.)
```

---

## 🧪 Phase 7: Testing Strategy

### 7.1 Manual Testing Checklist
- [ ] Register new user with valid email
- [ ] Register with existing email (should fail gracefully)
- [ ] Request login code for registered user
- [ ] Request login code for unregistered user (should fail)
- [ ] Verify correct code (should succeed)
- [ ] Verify incorrect code (should fail)
- [ ] Verify expired code (should fail)
- [ ] Verify used code (should fail)
- [ ] Rate limiting works (try 4 requests quickly)
- [ ] Email is actually sent and received

### 7.2 Edge Cases to Test
- Invalid email formats
- Very long email addresses
- Special characters in email
- Case sensitivity (email should be case-insensitive)
- Multiple codes for same email (old ones should be invalidated)
- Code expiration timing
- Database connection failures
- Email service failures

---

## 🚀 Phase 8: Implementation Order

### Step 1: Setup & Dependencies
1. Install required npm packages
2. Create `.env` file with email configuration
3. Update Prisma schema with LoginCode model
4. Run migration

### Step 2: Core Services
1. Create `services/emailService.js` - Email sending
2. Create `services/codeService.js` - Code generation
3. Create `services/authService.js` - Auth logic
4. Test services independently

### Step 3: API Endpoints
1. Create `routes/authRoutes.js`
2. Implement `/api/auth/register`
3. Implement `/api/auth/request-code`
4. Implement `/api/auth/verify-code`
5. Wire routes in `index.js`

### Step 4: Security & Middleware
1. Add rate limiting middleware
2. Add input validation
3. Add error handling
4. Add CORS configuration

### Step 5: Testing & Refinement
1. Manual testing of all endpoints
2. Test edge cases
3. Test rate limiting
4. Verify email delivery
5. Code cleanup and optimization

---

## 📝 Phase 9: Email Template

### Login Code Email Template
**Subject**: `Your Piwko Login Code`

**Body** (Plain Text):
```
Hello!

Your login code is: 123456

This code will expire in 10 minutes.

If you didn't request this code, please ignore this email.

Best regards,
Piwko Team
```

**Body** (HTML - Optional):
```html
<!DOCTYPE html>
<html>
<head>
  <style>
    body { font-family: Arial, sans-serif; }
    .code { font-size: 32px; font-weight: bold; color: #0066cc; }
  </style>
</head>
<body>
  <h2>Your Piwko Login Code</h2>
  <p>Your login code is:</p>
  <p class="code">123456</p>
  <p>This code will expire in 10 minutes.</p>
  <p><small>If you didn't request this code, please ignore this email.</small></p>
</body>
</html>
```

---

## 🔄 Phase 10: Future Enhancements (Optional)

### 10.1 Additional Features
- **Email Verification**: Separate verification step before allowing login
- **Remember Device**: Option to remember device for X days
- **Two-Factor Authentication**: Additional security layer
- **Account Recovery**: Process for locked accounts
- **Login History**: Track login attempts and locations

### 10.2 Performance Optimizations
- **Code Cleanup Job**: Scheduled task to delete expired codes
- **Email Queue**: Use queue system (Bull, RabbitMQ) for email sending
- **Caching**: Cache user lookups with Redis
- **Database Indexing**: Optimize queries with proper indexes

### 10.3 Monitoring & Logging
- Log all authentication attempts
- Monitor email delivery rates
- Track failed login attempts
- Alert on suspicious activity

---

## ✅ Phase 11: Deployment Checklist

Before deploying to production:

- [ ] Change `JWT_SECRET` to strong random value
- [ ] Update email credentials (use production email account)
- [ ] Set `NODE_ENV=production`
- [ ] Enable HTTPS
- [ ] Review and tighten rate limits
- [ ] Test email delivery in production environment
- [ ] Set up error monitoring (Sentry, etc.)
- [ ] Configure CORS for production domain
- [ ] Review security headers
- [ ] Backup database before migration
- [ ] Run production migration
- [ ] Test all endpoints in production

---

## 📚 Additional Notes

### Email Service Providers
- **Gmail**: Requires app-specific password (not regular password)
- **SendGrid**: Good for production, has free tier
- **Mailgun**: Reliable, good for transactional emails
- **AWS SES**: Cost-effective for high volume

### Code Generation
- Use cryptographically secure random number generator
- Ensure codes are numeric (easier for users to type)
- Consider avoiding confusing characters (0 vs O, 1 vs I)

### Session Management
- JWT tokens can be stored in localStorage (frontend)
- Include user email in JWT payload
- Set appropriate expiration (e.g., 7 days)
- Implement token refresh mechanism if needed

---

## 🎯 Success Criteria

The authentication system is complete when:
1. ✅ Users can register with email
2. ✅ Users receive login codes via email
3. ✅ Users can login with valid codes
4. ✅ Invalid/expired codes are rejected
5. ✅ Rate limiting prevents abuse
6. ✅ All security measures are in place
7. ✅ Error handling is comprehensive
8. ✅ System works in production environment

---

**End of Plan**

