require 'rails_helper'

RSpec.describe 'Api::V1::FinanceTerms', type: :request do
  describe 'POST /api/v1/finance_terms' do
    let(:valid_params) do
      {
        finance_terms: {
          due_date: 1.month.from_now.to_date,
          insurance_policies_attributes: [
            {
              premium: 200.00,
              tax_fee: 50.00,
              insured_name: "John Doe"
            },
            {
              premium: 300.00,
              tax_fee: 50.00,
              insured_name: "Jane Smith"
            }
          ]
        }
      }
    end
    
    context 'with valid parameters' do
      it 'creates finance terms with correct calculations' do
        expect {
          post '/api/v1/finance_terms', params: valid_params, as: :json
        }.to change(FinanceTerm, :count).by(1)
         .and change(InsurancePolicy, :count).by(2)
        
        expect(response).to have_http_status(:created)
        
        json_response = JSON.parse(response.body)
        expect(json_response['downpayment']).to eq('200.0')
        expect(json_response['amount_financed']).to eq('400.0')
        expect(json_response['status']).to eq('non_agreed')
        expect(json_response['insurance_policies'].length).to eq(2)
      end
    end
    
    context 'with invalid parameters' do
      let(:invalid_params) do
        {
          finance_terms: {
            due_date: 1.day.ago,  # Past date
            insurance_policies_attributes: [
              {
                premium: -100,  # Negative premium
                tax_fee: 50.00,
                insured_name: ""  # Empty name
              }
            ]
          }
        }
      end
      
      it 'returns validation errors' do
        post '/api/v1/finance_terms', params: invalid_params, as: :json
        
        expect(response).to have_http_status(:unprocessable_entity)
        
        json_response = JSON.parse(response.body)
        expect(json_response['error']['message']).to eq('Validation failed')
        expect(json_response['error']['details']).to be_present
      end
    end
  end
  
  describe 'PATCH /api/v1/finance_terms/:id/agree' do
    let!(:finance_term) do
      ft = FinanceTerm.new(due_date: 1.month.from_now, status: :non_agreed)
      ft.insurance_policies.build(premium: 100.00, tax_fee: 25.00, insured_name: "Test Customer")
      ft.save!
      ft
    end
    
    it 'successfully agrees to finance terms' do
      expect {
        patch "/api/v1/finance_terms/#{finance_term.id}/agree"
      }.to change { finance_term.reload.status }.from('non_agreed').to('agreed')
      
      expect(response).to have_http_status(:ok)
      
      json_response = JSON.parse(response.body)
      expect(json_response['status']).to eq('agreed')
      expect(json_response['agreed_at']).to be_present
    end
    
    it 'returns 404 for non-existent finance term' do
      patch '/api/v1/finance_terms/99999/agree'
      
      expect(response).to have_http_status(:not_found)
      
      json_response = JSON.parse(response.body)
      expect(json_response['error']['message']).to eq('Finance term not found')
    end
  end
  
  describe 'GET /api/v1/finance_terms' do
    let!(:agreed_term) do
      ft = FinanceTerm.new(due_date: 2.months.from_now, status: :agreed, agreed_at: 1.day.ago)
      ft.insurance_policies.build(premium: 500.00, tax_fee: 100.00, insured_name: "Agreed Customer")
      ft.save!
      ft
    end
    
    let!(:non_agreed_term) do
      ft = FinanceTerm.new(due_date: 1.month.from_now, status: :non_agreed)
      ft.insurance_policies.build(premium: 100.00, tax_fee: 25.00, insured_name: "Pending Customer")
      ft.save!
      ft
    end
    
    it 'returns all finance terms with pagination' do
      get '/api/v1/finance_terms'
      
      expect(response).to have_http_status(:ok)
      
      json_response = JSON.parse(response.body)
      expect(json_response['data']).to be_an(Array)
      expect(json_response['pagination']).to include('page', 'per_page', 'total')
    end
    
    it 'filters by status' do
      get '/api/v1/finance_terms', params: { status: 'agreed' }
      
      expect(response).to have_http_status(:ok)
      
      json_response = JSON.parse(response.body)
      expect(json_response['data'].length).to eq(1)
      expect(json_response['data'].first['status']).to eq('agreed')
    end
    
    it 'filters by downpayment amount' do
      get '/api/v1/finance_terms', params: { downpayment_filter: 'gt:100' }
      
      expect(response).to have_http_status(:ok)
      
      json_response = JSON.parse(response.body)
      # Should only return the agreed_term with higher downpayment
      expect(json_response['data'].length).to eq(1)
      expect(json_response['data'].first['downpayment'].to_f).to be > 100
    end
  end
end
