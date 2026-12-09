class ModernizeAureliaLedgerSchema < ActiveRecord::Migration[7.2]
  def up
    add_column :users, :currency, :string, default: 'USD', null: false
    add_column :users, :locale, :string, default: 'en', null: false

    add_column :categories, :color_accent, :string, default: '#B45309', null: false
    add_column :categories, :monthly_budget, :decimal, precision: 12, scale: 2, default: 500.0, null: false
    add_index :categories, %i[author_id name]

    change_column :payments, :amount, :decimal, precision: 12, scale: 2, default: 0.0, null: false
    add_column :payments, :transaction_type, :integer, default: 0, null: false
    add_column :payments, :occurred_at, :datetime, null: false, default: -> { 'CURRENT_TIMESTAMP' }
    add_column :payments, :notes, :text

    add_index :payments, %i[author_id occurred_at]
    add_index :payments, %i[author_id transaction_type]
    add_index :category_payments, %i[category_id payment_id], unique: true
  end

  def down
    remove_index :category_payments, %i[category_id payment_id]
    remove_index :payments, %i[author_id transaction_type]
    remove_index :payments, %i[author_id occurred_at]
    remove_column :payments, :notes
    remove_column :payments, :occurred_at
    remove_column :payments, :transaction_type
    change_column :payments, :amount, :integer

    remove_index :categories, %i[author_id name]
    remove_column :categories, :monthly_budget
    remove_column :categories, :color_accent

    remove_column :users, :locale
    remove_column :users, :currency
  end
end
