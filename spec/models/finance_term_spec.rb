require 'rails_helper'

RSpec.describe FinanceTerm, type: :model do
  describe 'business logic calculations' do
    let(:finance_term) { FinanceTerm.new(due_date: 1.month.from_now, status: :non_agreed) }
    
    context 'with PDF example data' do
      before do
        finance_term.insurance_policies.build([
          { premium: 200.00, tax_fee: 50.00, insured_name: "John Doe" },
          { premium: 300.00, tax_fee: 50.00, insured_name: "Jane Smith" }
        ])
        finance_term.save!
      end
      
      it 'calculates downpayment correctly' do
        # Policy A: (200 * 0.20) + 50 = 90
        # Policy B: (300 * 0.20) + 50 = 110
        # Total: 90 + 110 = 200
        expect(finance_term.downpayment).to eq(200.0)
      end
      
      it 'calculates amount financed correctly' do
        # Total amount: (200 + 50) + (300 + 50) = 600
        # Amount financed: 600 - 200 = 400
        expect(finance_term.amount_financed).to eq(400.0)
      end
    end
    
    context 'individual policy calculations' do
      let(:policy) { InsurancePolicy.new(premium: 200.00, tax_fee: 50.00, insured_name: "Test Customer") }
      
      it 'calculates individual downpayment using formula' do
        # Formula: (premium * 0.20) + tax_fee
        # (200 * 0.20) + 50 = 40 + 50 = 90
        expect(policy.calculate_downpayment).to eq(90.0)
      end
    end
  end
  
  describe 'status management and immutability' do
    let(:finance_term) do
      ft = FinanceTerm.new(due_date: 1.month.from_now, status: :non_agreed)
      ft.insurance_policies.build(premium: 100.00, tax_fee: 25.00, insured_name: "Test Customer")
      ft.save!
      ft
    end
    
    it 'starts with non_agreed status' do
      expect(finance_term.status).to eq('non_agreed')
      expect(finance_term.agreed_at).to be_nil
    end
    
    it 'sets agreed_at timestamp when status changes to agreed' do
      expect {
        finance_term.update!(status: :agreed)
      }.to change { finance_term.agreed_at }.from(nil)
      
      expect(finance_term.status).to eq('agreed')
      expect(finance_term.agreed_at).to be_within(1.second).of(Time.current)
    end
    
    it 'prevents modification of agreed finance terms' do
      finance_term.update!(status: :agreed)
      
      expect {
        finance_term.update!(due_date: 1.year.from_now)
      }.to raise_error(ActiveRecord::RecordInvalid, /Cannot modify agreed finance terms/)
    end
  end
  
  describe 'validations' do
    it 'requires due_date to be in the future' do
      finance_term = FinanceTerm.new(due_date: 1.day.ago, status: :non_agreed)
      finance_term.insurance_policies.build(premium: 100.00, tax_fee: 25.00, insured_name: "Test")
      
      expect(finance_term).not_to be_valid
      expect(finance_term.errors[:due_date]).to include("must be in the future")
    end
  end
end
