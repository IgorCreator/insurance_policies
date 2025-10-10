# Rails Console Examples - Copy and paste these into `rails console`

# 📊 1. VIEWING DATA
FinanceTerm.count
InsurancePolicy.count
FinanceTerm.all
ft = FinanceTerm.first
ft.downpayment
ft.status
ft.due_date

# 💰 HUMAN-READABLE AMOUNTS (to avoid scientific notation like 0.4e3)
ft.downpayment.to_f          # Convert to float: 200.0
ft.amount_financed.to_f      # Convert to float: 400.0
ft.formatted_downpayment     # Formatted with $: "$200.0"
ft.formatted_amount_financed # Formatted with $: "$400.0"
"$#{ft.downpayment}"         # Quick inline formatting: "$200.0"

# 🔍 2. QUERYING DATA
FinanceTerm.find(1)
FinanceTerm.where(status: :agreed)
FinanceTerm.where(status: :non_agreed)
FinanceTerm.by_status(:agreed)
FinanceTerm.by_downpayment_gt(200)
FinanceTerm.by_downpayment_lt(100)
FinanceTerm.by_status(:non_agreed).by_downpayment_gt(100)

# ✏️ 3. CREATING NEW RECORDS
ft = FinanceTerm.new(due_date: 2.months.from_now, status: :non_agreed)
ft.insurance_policies.build(premium: 500.00, tax_fee: 75.00, insured_name: 'Test Customer')
ft.save

# 📝 4. UPDATING RECORDS
ft = FinanceTerm.find(1)
ft.update(due_date: 1.week.from_now)
ft.update(status: :agreed)

# Try to modify an agreed term (should fail)
agreed_ft = FinanceTerm.find(2)
agreed_ft.update(due_date: 1.year.from_now)

# 🔗 5. WORKING WITH ASSOCIATIONS
ft = FinanceTerm.first
ft.insurance_policies
policy = InsurancePolicy.first
policy.finance_term
FinanceTerm.all.map { |ft| [ ft.id, ft.insurance_policies.count ] }

# 🧮 6. TESTING CALCULATIONS
policy = InsurancePolicy.first
policy.calculate_downpayment
policy = InsurancePolicy.find_by(insured_name: 'Sarah Johnson')
policy.calculate_downpayment

# 🔍 7. ADVANCED QUERIES
FinanceTerm.joins(:insurance_policies).group('finance_terms.id').having('COUNT(insurance_policies.id) > 1')
InsurancePolicy.where('insured_name LIKE ?', '%LLC%')
FinanceTerm.order(:downpayment)
FinanceTerm.order(downpayment: :desc)

# 🗑️ 8. DELETING RECORDS
ft = FinanceTerm.last
ft.destroy
FinanceTerm.where(status: :non_agreed).destroy_all

# 🔄 9. RELOAD DATA
FinanceTerm.destroy_all
load Rails.root.join('db', 'seeds.rb')

# 💡 TIPS:
# - Use 'reload!' to reload code after making changes
# - Use 'exit' to leave the console
# - Use 'pp' for pretty printing: pp FinanceTerm.all

# 🚀 PHASE 3: API TESTING COMMANDS

# ✅ USER STORY 1: Create Finance Terms (PDF Example)
ft = FinanceTerm.new(due_date: 1.month.from_now, status: :non_agreed)
ft.insurance_policies.build([
  { premium: 200.00, tax_fee: 50.00, insured_name: "Test Customer 1" },
  { premium: 300.00, tax_fee: 50.00, insured_name: "Test Customer 2" }
])
ft.save
ft.downpayment  # Should be 200.0
ft.amount_financed  # Should be 400.0

# ✅ USER STORY 2: Agree to Finance Terms
ft_to_agree = FinanceTerm.by_status(:non_agreed).first
ft_to_agree.update(status: :agreed)
ft_to_agree.agreed_at  # Should show timestamp

# Test immutability (should fail)
ft_to_agree.update(due_date: 1.year.from_now)

# ✅ USER STORY 3: Filtering and Sorting
FinanceTerm.by_status(:agreed).count
FinanceTerm.by_status(:non_agreed).count
FinanceTerm.by_downpayment_gt(200).count
FinanceTerm.by_downpayment_lt(100).count
FinanceTerm.by_status(:non_agreed).by_downpayment_gt(100).count
FinanceTerm.order(:downpayment).first.downpayment
FinanceTerm.order(downpayment: :desc).first.downpayment

# 🧮 Verify PDF Calculation
policy = InsurancePolicy.find_by(insured_name: 'Sarah Johnson')
policy.calculate_downpayment  # Should be 90.0: (200 * 0.20) + 50
