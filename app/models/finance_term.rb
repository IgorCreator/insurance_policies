class FinanceTerm < ApplicationRecord
  has_many :insurance_policies, dependent: :destroy

  # Status enum
  enum :status, { non_agreed: 0, agreed: 1 }

  # Validations
  validates :due_date, presence: true
  validates :downpayment, presence: true, numericality: { greater_than: 0 }
  validates :amount_financed, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validate :due_date_in_future
  validate :cannot_modify_if_agreed

  # Callbacks
  before_validation :calculate_amounts, if: :insurance_policies_changed?
  before_update :set_agreed_at, if: :will_save_change_to_status?

  # Scopes for filtering
  scope :by_downpayment_gt, ->(amount) { where("downpayment > ?", amount) }
  scope :by_downpayment_lt, ->(amount) { where("downpayment < ?", amount) }
  scope :by_downpayment_eq, ->(amount) { where(downpayment: amount) }
  scope :by_status, ->(status) { where(status: status) }

  # Accept nested attributes for creating policies with finance terms
  accepts_nested_attributes_for :insurance_policies, allow_destroy: false

  # Format amounts for human readability
  def formatted_downpayment
    "$#{downpayment.to_f}"
  end

  def formatted_amount_financed
    "$#{amount_financed.to_f}"
  end

  private

  def due_date_in_future
    return unless due_date.present?

    errors.add(:due_date, "must be in the future") if due_date <= Date.current
  end

  def cannot_modify_if_agreed
    return unless agreed? && changed? && persisted?

    # Allow only status changes from non_agreed to agreed
    allowed_changes = changes.keys - [ "status", "agreed_at", "updated_at" ]
    return if allowed_changes.empty?

    errors.add(:base, "Cannot modify agreed finance terms")
  end

  def insurance_policies_changed?
    insurance_policies.any?(&:changed?) || insurance_policies.any?(&:new_record?)
  end

  def calculate_amounts
    return unless insurance_policies.any?

    total_downpayment = insurance_policies.sum { |policy| policy.calculate_downpayment }
    total_amount = insurance_policies.sum { |policy| policy.premium + policy.tax_fee }

    self.downpayment = total_downpayment
    self.amount_financed = total_amount - total_downpayment
  end

  def set_agreed_at
    self.agreed_at = Time.current if agreed?
  end
end
