# Ascend Insurance Policies API

A Ruby on Rails REST API for managing insurance policies and finance terms to support an online checkout experience.

## Overview

This API provides functionality to:
- Create finance terms agreements for multiple insurance policies
- Accept/agree to finance terms
- List and filter finance terms with sorting capabilities

## Core Concepts

### Insurance Policy
- **Premium**: Amount to pay for the policy (net of fees)
- **Tax Fee**: Additional fee for the policy
- **Insured Name**: Customer name purchasing the policy

### Finance Terms
- **Downpayment**: Initial payment amount
  - Formula: `(premium * 0.20) + tax_fee` for each policy
- **Due Date**: Last day terms will be honored
- **Amount Financed**: Total amount - total downpayment
- **Status**: Whether terms have been agreed to or not

## API Endpoints

### Create Finance Terms
```
POST /api/v1/finance_terms
Content-Type: application/json

{
  "finance_terms": {
    "due_date": "2023-12-12",
    "insurance_policies": [
      {
        "premium": 200.00,
        "tax_fee": 50.00,
        "insured_name": "John Doe"
      },
      {
        "premium": 300.00,
        "tax_fee": 50.00,
        "insured_name": "Jane Smith"
      }
    ]
  }
}
```

**Response:**
```json
{
  "id": 1,
  "due_date": "2023-12-12",
  "downpayment": 200.00,
  "amount_financed": 400.00,
  "status": "pending",
  "insurance_policies": [
    {
      "id": 1,
      "premium": 200.00,
      "tax_fee": 50.00,
      "insured_name": "John Doe"
    },
    {
      "id": 2,
      "premium": 300.00,
      "tax_fee": 50.00,
      "insured_name": "Jane Smith"
    }
  ]
}
```

### Agree to Finance Terms
```
PATCH /api/v1/finance_terms/:id/agree
```

**Response:**
```json
{
  "id": 1,
  "due_date": "2023-12-12",
  "downpayment": 200.00,
  "amount_financed": 400.00,
  "status": "agreed",
  "agreed_at": "2023-10-08T15:30:00Z"
}
```

### List Finance Terms
```
GET /api/v1/finance_terms?downpayment_filter=gt:200&status=agreed&sort_by=downpayment&sort_order=desc
```

**Query Parameters:**
- `downpayment_filter`: Filter by downpayment amount
  - `gt:amount` - greater than
  - `lt:amount` - less than
  - `eq:amount` - equal to
- `status`: Filter by status (`agreed` or `pending`)
- `sort_by`: Sort field (`downpayment` or `due_date`)
- `sort_order`: Sort direction (`asc` or `desc`)
- `page`: Page number for pagination
- `per_page`: Items per page (default: 25)

## Technical Architecture

### Why Ruby on Rails?
- Rapid API development with conventions
- Built-in JSON serialization
- Excellent testing framework
- Strong validation and error handling
- RESTful routing conventions

### Database Design
- PostgreSQL for production reliability
- Support for complex queries and indexing
- ACID compliance for financial data

### Architecture Patterns
- RESTful API design
- Service objects for business logic
- Serializers for JSON responses
- Strong parameter validation
- Comprehensive error handling

## Getting Started

### Prerequisites
- Ruby 3.0+
- PostgreSQL 12+
- Bundler gem

### Installation

1. Clone the repository:
```bash
git clone https://github.com/IgorCreator/insurance_policies.git
cd insurance_policies
```

2. Install dependencies:
```bash
bundle install
```

3. Setup database:
```bash
rails db:create
rails db:migrate
```

4. Start the server:
```bash
rails server
```

The API will be available at `http://localhost:3000`

### Running Tests
```bash
rspec
```

## Error Handling

The API returns structured error responses:

```json
{
  "error": {
    "message": "Validation failed",
    "details": {
      "premium": ["must be greater than 0"],
      "due_date": ["can't be in the past"]
    }
  }
}
```

**HTTP Status Codes:**
- `200` - Success
- `201` - Created
- `400` - Bad Request (validation errors)
- `404` - Not Found
- `422` - Unprocessable Entity
- `500` - Internal Server Error

## Development Notes

This project was built as a take-home exercise focusing on:
- Clean API design for third-party consumption
- Proper data modeling for financial calculations
- Comprehensive validation and error handling
- Production-ready code structure

**Development Time:** ~3 hours total