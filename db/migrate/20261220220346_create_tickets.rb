class CreateTickets < ActiveRecord::Migration[8.1]
  def change
    create_table :tickets do |t|
      t.string :title
      t.text :body
      t.string :customer
      t.string :status
      t.string :category
      t.string :severity
      t.json :route
      t.text :draft_response
      t.text :final_response
      t.datetime :approved_at
      t.boolean :edited_by_human
      t.text :error_message

      t.timestamps
    end
  end
end
