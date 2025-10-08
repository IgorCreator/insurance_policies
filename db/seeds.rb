# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database with sample finance terms and insurance policies..."

# Clear existing data
FinanceTerm.destroy_all

# Create sample finance terms with insurance policies
# Example 1: Two policies (matches the PDF example)
finance_term_1 = FinanceTerm.new(
  due_date: 1.month.from_now.to_date,
  status: :non_agreed
)

finance_term_1.insurance_policies.build([
  {
    premium: 200.00,
    tax_fee: 50.00,
    insured_name: "Sarah Johnson"
  },
  {
    premium: 300.00,
    tax_fee: 50.00,
    insured_name: "Michael Chen"
  }
])

# Calculate amounts and save
finance_term_1.send(:calculate_amounts)
finance_term_1.save!

# Example 2: Single high-value policy (agreed status)
finance_term_2 = FinanceTerm.new(
  due_date: 2.months.from_now.to_date,
  status: :agreed,
  agreed_at: 1.day.ago
)

finance_term_2.insurance_policies.build(
  premium: 1000.00,
  tax_fee: 100.00,
  insured_name: "Rodriguez Family Trust"
)

finance_term_2.send(:calculate_amounts)
finance_term_2.save!

# Example 3: Three smaller policies (non-agreed)
finance_term_3 = FinanceTerm.new(
  due_date: 3.weeks.from_now.to_date,
  status: :non_agreed
)

finance_term_3.insurance_policies.build([
  {
    premium: 150.00,
    tax_fee: 25.00,
    insured_name: "Lisa Thompson"
  },
  {
    premium: 250.00,
    tax_fee: 30.00,
    insured_name: "James Martinez"
  },
  {
    premium: 180.00,
    tax_fee: 20.00,
    insured_name: "Anderson & Associates LLC"
  }
])

finance_term_3.send(:calculate_amounts)
finance_term_3.save!

# Example 4: Low downpayment scenario
finance_term_4 = FinanceTerm.new(
  due_date: 6.weeks.from_now.to_date,
  status: :non_agreed
)

finance_term_4.insurance_policies.build(
  premium: 100.00,
  tax_fee: 15.00,
  insured_name: "Patricia Williams"
)

finance_term_4.send(:calculate_amounts)
finance_term_4.save!

puts "✅ Created #{FinanceTerm.count} finance terms with #{InsurancePolicy.count} insurance policies"
puts ""
puts "📊 Sample Data Summary:"
FinanceTerm.includes(:insurance_policies).each_with_index do |ft, index|
  puts "#{index + 1}. Finance Term ##{ft.id}"
  puts "   Due Date: #{ft.due_date}"
  puts "   Downpayment: $#{ft.downpayment}"
  puts "   Amount Financed: $#{ft.amount_financed}"
  puts "   Status: #{ft.status}"
  puts "   Policies: #{ft.insurance_policies.count}"
  ft.insurance_policies.each do |policy|
    puts "     - #{policy.insured_name}: Premium $#{policy.premium}, Tax $#{policy.tax_fee}"
  end
  puts ""
end

puts "🚀 Ready to test API endpoints!"
