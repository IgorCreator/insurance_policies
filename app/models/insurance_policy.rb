class InsurancePolicy < ApplicationRecord
  belongs_to :finance_term
  
  # Validations
  validates :premium, presence: true, numericality: { greater_than: 0 }
  validates :tax_fee, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :insured_name, presence: true, length: { minimum: 2, maximum: 100 }
  
  # Calculate downpayment for this policy
  # Formula: (premium * 0.20) + tax_fee
  def calculate_downpayment
    return 0 unless premium.present? && tax_fee.present?
    
    (premium * 0.20) + tax_fee
  end
  
  # Total amount for this policy
  def total_amount
    premium + tax_fee
  end
end
