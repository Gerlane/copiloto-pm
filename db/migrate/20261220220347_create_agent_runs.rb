class CreateAgentRuns < ActiveRecord::Migration[8.1]
  def change
    create_table :agent_runs do |t|
      t.references :ticket, null: false, foreign_key: true
      t.string :agent
      t.integer :position
      t.string :status
      t.json :input
      t.json :output
      t.integer :duration_ms
      t.integer :input_tokens
      t.integer :output_tokens
      t.text :error

      t.timestamps
    end
  end
end
