class PaymentsController < ApplicationController
  before_action :set_category

  def new
    @payment = current_user.payments.build(occurred_at: Time.current, transaction_type: :expense)
    @categories = current_user.categories.ordered
  end

  def create
    @payment = current_user.payments.build(payment_params)
    raw_ids = Array(params.dig(:payment, :category_ids)).reject(&:blank?)
    raw_ids << @category.id if raw_ids.empty?
    @payment.categories = current_user.categories.where(id: raw_ids)

    if @payment.save
      redirect_to category_path(@category), notice: t('flash.transaction_created')
    else
      @categories = current_user.categories.ordered
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_category
    @category = current_user.categories.find(params[:category_id])
  end

  def payment_params
    params.require(:payment).permit(:name, :amount, :transaction_type, :occurred_at, :notes)
  end
end
