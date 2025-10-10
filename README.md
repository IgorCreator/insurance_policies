# Insurance Policies Finance API

A Ruby on Rails API for managing insurance policy financing terms. This application allows third-party integrators to create finance agreements for multiple insurance policies, track customer acceptance, and query financing data with flexible filtering options.

## Table of Contents

- [Overview](#overview)
- [Getting Started](#getting-started)
- [API Endpoints](#api-endpoints)
- [Business Logic](#business-logic)
- [Testing](#testing)
- [Architecture Decisions](#architecture-decisions)

## Overview

This API handles the financial aspects of insurance policy purchases, specifically managing:

- **Insurance Policies**: Individual policies with premiums and tax fees
- **Finance Terms**: Agreements that bundle multiple policies with calculated payment terms
- **Customer Acceptance**: Tracking when customers agree to financing terms

### Core Concepts

**Finance Terms** represent a financing agreement that can include multiple insurance policies. When created, the system automatically calculates:

- **Downpayment**: 20% of each policy's premium plus the full tax fee
- **Amount Financed**: Total cost minus total downpayment
- **Due Date**: When the financing terms expire

Once a customer agrees to the terms, they become immutable to ensure financial integrity.

## Getting Started

### Prerequisites

- Ruby 3.2.6 (managed with rbenv)
- Rails 8.0.3
- SQLite3

### Installation

1. **Clone the repository**

   ```bash
   git clone git@github.com:IgorCreator/insurance_policies.git
   cd insurance_policies
   ```

2. **Install dependencies**

   ```bash
   bundle install
   ```

3. **Set up the database**

   ```bash
   rails db:create
   rails db:migrate
   rails db:seed
   ```

4. **Start the server**
   ```bash
   rails server
   ```

The API will be available at `http://localhost:3000`

### Quick Test

Once the server is running, try creating your first finance term:

```bash
curl -X POST http://localhost:3000/api/v1/finance_terms \
  -H "Content-Type: application/json" \
  -d '{
    "finance_terms": {
      "due_date": "2025-12-31",
      "insurance_policies_attributes": [
        {
          "premium": 200.00,
          "tax_fee": 50.00,
          "insured_name": "John Doe"
        }
      ]
    }
  }'
```

## API Endpoints

All endpoints are versioned under `/api/v1/` and return JSON responses.

### Create Finance Terms

**POST** `/api/v1/finance_terms`

Creates a new financing agreement with one or more insurance policies.

**Request Body:**

```json
{
  "finance_terms": {
    "due_date": "2025-12-31",
    "insurance_policies_attributes": [
      {
        "premium": 200.0,
        "tax_fee": 50.0,
        "insured_name": "Customer Name"
      }
    ]
  }
}
```

**Response (201 Created):**

```json
{
  "id": 1,
  "due_date": "2025-12-31",
  "downpayment": "90.0",
  "amount_financed": "160.0",
  "status": "non_agreed",
  "agreed_at": null,
  "insurance_policies": [
    {
      "id": 1,
      "premium": "200.0",
      "tax_fee": "50.0",
      "insured_name": "Customer Name"
    }
  ]
}
```

### Agree to Finance Terms

**PATCH** `/api/v1/finance_terms/:id/agree`

Marks finance terms as agreed by the customer. Once agreed, terms cannot be modified.

**Response (200 OK):**

```json
{
  "id": 1,
  "status": "agreed",
  "agreed_at": "2025-10-08T18:30:45.123Z",
  "downpayment": "90.0",
  "amount_financed": "160.0"
}
```

### List and Filter Finance Terms

**GET** `/api/v1/finance_terms`

Retrieves finance terms with optional filtering, sorting, and pagination.

**Query Parameters:**

- `status`: Filter by agreement status (`agreed`, `non_agreed`)
- `downpayment_filter`: Filter by downpayment amount
  - `gt:amount` - greater than
  - `lt:amount` - less than
  - `eq:amount` - equal to
- `sort_by`: Sort field (`downpayment`, `due_date`)
- `sort_order`: Sort direction (`asc`, `desc`)
- `page`: Page number (default: 1)
- `per_page`: Results per page (default: 10)

**Examples:**

```bash
# Filter by status
GET /api/v1/finance_terms?status=agreed

# Filter by downpayment
GET /api/v1/finance_terms?downpayment_filter=gt:200

# Sort and paginate
GET /api/v1/finance_terms?sort_by=due_date&sort_order=asc&page=2&per_page=5

# Combined filtering
GET /api/v1/finance_terms?status=non_agreed&downpayment_filter=gt:100&sort_by=downpayment
```

**Response:**

```json
{
  "data": [
    {
      "id": 1,
      "due_date": "2025-12-31",
      "downpayment": "90.0",
      "amount_financed": "160.0",
      "status": "agreed",
      "insurance_policies": [...]
    }
  ],
  "pagination": {
    "page": 1,
    "per_page": 10,
    "total": 25,
    "total_pages": 3
  }
}
```

### Get Single Finance Term

**GET** `/api/v1/finance_terms/:id`

Retrieves a specific finance term with all associated insurance policies.

### Error Responses

The API uses standard HTTP status codes and returns structured error messages:

**Validation Error (422):**

```json
{
  "error": {
    "message": "Validation failed",
    "details": {
      "due_date": ["must be in the future"],
      "insurance_policies.premium": ["must be greater than 0"]
    }
  }
}
```

**Not Found (404):**

```json
{
  "error": {
    "message": "Finance term not found"
  }
}
```

## Business Logic

### Calculation Formulas

The API automatically calculates financial amounts using these formulas:

**Per-Policy Downpayment:**

```
Downpayment = (Premium × 0.20) + Tax Fee
```

**Total Downpayment:**

```
Sum of all individual policy downpayments
```

**Amount Financed:**

```
(Sum of all premiums + Sum of all tax fees) - Total downpayment
```

### Example Calculation

For two policies:

- Policy A: Premium $200, Tax Fee $50
- Policy B: Premium $300, Tax Fee $50

**Calculations:**

- Policy A Downpayment: ($200 × 0.20) + $50 = $90
- Policy B Downpayment: ($300 × 0.20) + $50 = $110
- **Total Downpayment: $200**
- Total Amount: ($200 + $50) + ($300 + $50) = $600
- **Amount Financed: $400**

### Business Rules

1. **Due dates must be in the future** when creating finance terms
2. **Premiums must be positive** values
3. **Tax fees must be non-negative** values
4. **Insured names are required** and must be 2-100 characters
5. **Agreed terms are immutable** - no modifications allowed once accepted
6. **Automatic calculations** - downpayment and amount_financed are computed by the system

## Testing

### Running Tests

The application includes comprehensive test coverage:

```bash
# Run all tests
bundle exec rspec

# Run with detailed output
bundle exec rspec -f documentation

# Run specific test files
bundle exec rspec spec/models/finance_term_spec.rb
bundle exec rspec spec/requests/api/v1/finance_terms_spec.rb
```

### Test Coverage

- **Model Unit Tests**: Business logic, calculations, validations, and state management
- **API Integration Tests**: All endpoints, error handling, filtering, and sorting
- **14 test examples** covering all user stories and edge cases

### Manual Testing

Use the Rails console to interact with the models directly:

```bash
rails console

# Create finance terms
ft = FinanceTerm.new(due_date: 1.month.from_now, status: :non_agreed)
ft.insurance_policies.build(premium: 200.00, tax_fee: 50.00, insured_name: "Test Customer")
ft.save

# Check calculations
ft.downpayment  # Should be 90.0
ft.amount_financed  # Should be 160.0

# Test agreement process
ft.update(status: :agreed)
ft.agreed_at  # Should show timestamp
```

## Architecture Decisions

### Technology Choices

- **Ruby on Rails 8.0.3 API Mode**: Rapid development with built-in API features
- **SQLite**: Simple local development (easily changeable to PostgreSQL for production)
- **ActiveRecord**: Robust ORM with validations and business logic support
- **RSpec**: Comprehensive testing framework
- **CORS Enabled**: Ready for third-party API consumption

### API Design Principles

- **RESTful Design**: Standard HTTP methods and resource-based URLs
- **Versioning**: `/api/v1/` namespace for future API evolution
- **Nested Resources**: Insurance policies created within finance terms context
- **Immutability**: Financial data integrity through agreed terms protection
- **Comprehensive Filtering**: Flexible query options for different business needs

### Data Model Design

- **Single Transaction Approach**: Finance terms and policies created together
- **Calculated Fields**: Automatic computation of financial amounts
- **Status Tracking**: Clear agreement workflow with timestamps
- **Validation at Multiple Levels**: Both model and API-level validation

### Error Handling Strategy

- **Structured Responses**: Consistent error format across all endpoints
- **Detailed Validation Messages**: Field-specific error details for easy debugging
- **Standard HTTP Codes**: 400, 404, 422 for different error types
- **Third-Party Friendly**: Clear error messages for API consumers

---

**Questions or Issues?** This API was built as a take-home exercise demonstrating RESTful API design, financial calculations, and comprehensive testing. The codebase prioritizes clarity, maintainability, and proper separation of concerns.
