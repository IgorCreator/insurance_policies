class Api::V1::FinanceTermsController < ApplicationController
  before_action :set_finance_term, only: [:show, :agree]
  
  # POST /api/v1/finance_terms
  # User Story 1: Create finance terms with multiple insurance policies
  def create
    @finance_term = FinanceTerm.new(finance_term_params.except(:insurance_policies_attributes))
    
    # Build insurance policies from the nested attributes
    if finance_term_params[:insurance_policies_attributes].present?
      finance_term_params[:insurance_policies_attributes].each do |policy_attrs|
        @finance_term.insurance_policies.build(policy_attrs.permit(:premium, :tax_fee, :insured_name))
      end
    end
    
    if @finance_term.save
      render json: finance_term_response(@finance_term), status: :created
    else
      render json: error_response(@finance_term.errors), status: :unprocessable_entity
    end
  end
  
  # GET /api/v1/finance_terms/:id
  def show
    render json: finance_term_response(@finance_term)
  end
  
  # GET /api/v1/finance_terms
  # User Story 3: List and filter finance terms
  def index
    @finance_terms = FinanceTerm.includes(:insurance_policies)
    
    # Apply filters
    @finance_terms = apply_filters(@finance_terms)
    
    # Apply sorting
    @finance_terms = apply_sorting(@finance_terms)
    
    # Pagination (basic implementation)
    page = params[:page]&.to_i || 1
    per_page = [params[:per_page]&.to_i || 25, 100].min
    
    @finance_terms = @finance_terms.limit(per_page).offset((page - 1) * per_page)
    
    render json: {
      data: @finance_terms.map { |ft| finance_term_response(ft) },
      pagination: {
        page: page,
        per_page: per_page,
        total: FinanceTerm.count
      }
    }
  end
  
  # PATCH /api/v1/finance_terms/:id/agree
  # User Story 2: Agree to finance terms
  def agree
    if @finance_term.update(status: :agreed)
      render json: finance_term_response(@finance_term)
    else
      render json: error_response(@finance_term.errors), status: :unprocessable_entity
    end
  end
  
  private
  
  def set_finance_term
    @finance_term = FinanceTerm.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: error_response("Finance term not found"), status: :not_found
  end
  
  def finance_term_params
    params.require(:finance_terms).permit(
      :due_date,
      insurance_policies_attributes: [:premium, :tax_fee, :insured_name]
    )
  end
  
  def apply_filters(scope)
    # Filter by downpayment amount
    if params[:downpayment_filter].present?
      filter_parts = params[:downpayment_filter].split(':')
      if filter_parts.length == 2
        operator, amount = filter_parts
        amount = amount.to_f
        
        case operator
        when 'gt'
          scope = scope.by_downpayment_gt(amount)
        when 'lt'
          scope = scope.by_downpayment_lt(amount)
        when 'eq'
          scope = scope.by_downpayment_eq(amount)
        end
      end
    end
    
    # Filter by status
    if params[:status].present? && ['agreed', 'non_agreed'].include?(params[:status])
      scope = scope.by_status(params[:status])
    end
    
    scope
  end
  
  def apply_sorting(scope)
    sort_by = params[:sort_by]
    sort_order = params[:sort_order] == 'desc' ? :desc : :asc
    
    case sort_by
    when 'downpayment'
      scope.order(downpayment: sort_order)
    when 'due_date'
      scope.order(due_date: sort_order)
    else
      scope.order(created_at: :desc) # Default sort
    end
  end
  
  def finance_term_response(finance_term)
    {
      id: finance_term.id,
      due_date: finance_term.due_date,
      downpayment: finance_term.downpayment,
      amount_financed: finance_term.amount_financed,
      status: finance_term.status,
      agreed_at: finance_term.agreed_at,
      created_at: finance_term.created_at,
      updated_at: finance_term.updated_at,
      insurance_policies: finance_term.insurance_policies.map do |policy|
        {
          id: policy.id,
          premium: policy.premium,
          tax_fee: policy.tax_fee,
          insured_name: policy.insured_name
        }
      end
    }
  end
  
  def error_response(errors)
    if errors.is_a?(String)
      { error: { message: errors } }
    else
      { 
        error: { 
          message: "Validation failed",
          details: errors.full_messages.reduce({}) do |hash, message|
            field = message.split(' ').first.downcase
            hash[field] ||= []
            hash[field] << message
            hash
          end
        }
      }
    end
  end
end
