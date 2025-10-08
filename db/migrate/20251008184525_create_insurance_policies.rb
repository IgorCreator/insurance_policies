class CreateInsurancePolicies < ActiveRecord::Migration[8.0]
  def change
    create_table :insurance_policies do |t|
      t.decimal :premium, precision: 10, scale: 2, null: false
      t.decimal :tax_fee, precision: 10, scale: 2, null: false
      t.string :insured_name, null: false
      t.references :finance_term, null: false, foreign_key: true

      t.timestamps
    end

  end
end
