class CreateFinanceTerms < ActiveRecord::Migration[8.0]
  def change
    create_table :finance_terms do |t|
      t.date :due_date, null: false
      t.decimal :downpayment, precision: 10, scale: 2, null: false
      t.decimal :amount_financed, precision: 10, scale: 2, null: false
      t.integer :status, default: 0, null: false
      t.datetime :agreed_at, null: true

      t.timestamps
    end

    add_index :finance_terms, :status
    add_index :finance_terms, :downpayment
    add_index :finance_terms, :due_date
  end
end
