# RIDEON — API Integration Synchronization

## Project Information

- Date: 29 December 2026
- API Version: v1
- Backend Revision: 1.0.0-production
- Backend Reference Commit: 1dc96fb
- Integration Branch: feature/api-integration
- Backend Status: Deployed
- Frontend Status: Integration In Progress

## Official Backend Reference

Repository:
https://github.com/Sams-Yd/RIDEON-Backend

Documentation:
https://github.com/Sams-Yd/RIDEON-Backend/tree/develop/docs

## Documentation

- Active: docs/api/backend-production-v1
- Archive: docs/api/backend-v1

## Production API

Base URL:
https://rideon-backend-production.up.railway.app/api/v1/

Health Check:
https://rideon-backend-production.up.railway.app/api/v1/health

## API Standards

| Component | Standard |
|---|---|
| Protocol | REST API |
| Transport | HTTPS |
| Authentication | Laravel Sanctum |
| Authorization | Bearer Token |
| Token Expiration | 30 days |
| Refresh Token | Not Supported |
| Response Format | JSON |
| API Prefix | /api/v1 |
| JSON Naming | snake_case |
| Resource ID | Positive Integer |
| Monetary Value | Decimal String |
| Decimal Precision | 15,2 |
| Date Format | YYYY-MM-DD |
| Timestamp | ISO 8601 |
| Business Timezone | Asia/Jakarta |
| Default Pagination | 20 |
| Maximum Pagination | 100 |

## Backend Readiness

| Module | Status |
|---|---|
| Authentication | READY |
| User Profile | READY |
| Income and Tip | READY |
| Expense Category | READY |
| Expense | READY |
| Vehicle | READY |
| Service Reminder | READY |
| Service History | READY |
| Dashboard | READY |
| Financial Report | READY |
| Notification Settings | READY |
| Primary Vehicle | PENDING APPROVAL |

## Backend Verification

Results reported by Backend Developer:

- Architecture Regression: 32/32 PASS
- Automated Testing: 75/75 PASS
- Assertions: 534 PASS
- MySQL Runtime Testing: 16/16 PASS
- Production Smoke Testing: 20/20 PASS
- Implemented API Operations: 35/35

## Platform Enumeration

- gojek
- grab
- shopeefood
- maxim
- other

## Authentication Rules

- Use Sanctum Personal Access Token.
- Store access token in Secure Storage.
- Logout revokes the active token.
- Password change revokes all user tokens.
- Invalid or expired token returns HTTP 401.
- Login and register are limited to 5 requests per minute.
- Refresh token is not supported.
- Never expose credentials or tokens in logs.

## Business Rules

- Total income equals order income plus customer tip.
- Net income equals total income minus expenses.
- Backend calculates financial reports.
- Backend calculates service reminder dates.
- Service intervals use months.
- Business data is isolated by authenticated user.
- Never send user_id as the resource owner.

## Data Synchronization

- Backend is the single source of truth.
- Dummy data migration is not required.
- Local cache is optional.
- Offline write is excluded from MVP.
- Conflict resolution is excluded from MVP.
- Preserve local data until migration decisions are confirmed.
- Primary Vehicle is proposed for post-MVP.

## Integration Roadmap

- 14.1 API Contract Synchronization
- 14.2 API Client and Environment Configuration
- 14.3 Response Parser and Error Handling
- 14.4 DTO and Model Synchronization
- 14.5 Authentication Integration
- 14.6 Token, Session and Route Protection
- 14.7 User Profile Integration
- 14.8 Income and Tip Integration
- 14.9 Expense and Category Integration
- 14.10 Vehicle Integration
- 14.11 Service Reminder and History Integration
- 14.12 Dashboard and Financial Report Integration
- 14.13 Notification Settings and Final Data Sync

## Current Integration Status

- Production Documentation Import: COMPLETED
- API Foundation: PREPARED
- DTO Foundation: PREPARED
- Authentication Integration: IN PROGRESS
- Backend Deployment: REPORTED READY
- End-to-End Integration: PENDING
- Frontend Verification: NOT RUN
