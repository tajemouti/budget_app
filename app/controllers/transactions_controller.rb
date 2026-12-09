class TransactionsController < ApplicationController
  before_action :set_transaction, only: %i[edit update destroy]
  before_action :set_categories, only: %i[index new create edit update]

  def index
    @transactions = filtered_transactions
    @filtered_expenses = @transactions.select(&:expense?).sum(&:amount)
    @filtered_income = @transactions.select(&:income?).sum(&:amount)

    respond_to do |format|
      format.html
      format.csv do
        send_data(
          Payment.to_csv(@transactions),
          filename: "aurelia-ledger-transactions-#{Date.current}.csv",
          type: 'text/csv; charset=utf-8'
        )
      end
    end
  end

  def new
    @transaction = current_user.payments.build(
      occurred_at: Time.current,
      transaction_type: params[:transaction_type].presence_in(%w[expense income]) || 'expense'
    )
    @transaction.category_ids = [params[:category_id]] if params[:category_id].present?
  end

  def edit; end

  def create
    @transaction = current_user.payments.build(transaction_params)
    assign_scoped_categories(@transaction)

    if @transaction.save
      redirect_to transactions_path, notice: t('flash.transaction_created')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @transaction.assign_attributes(transaction_params)
    assign_scoped_categories(@transaction)

    if @transaction.save
      redirect_to transactions_path, notice: t('flash.transaction_updated')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @transaction.destroy
    redirect_to transactions_path, notice: t('flash.transaction_deleted')
  end

  private

  def set_transaction
    @transaction = current_user.payments.find(params[:id])
  end

  def set_categories
    @categories = current_user.categories.ordered
  end

  def filtered_transactions
    current_user.payments
      .includes(:categories)
      .search_query(params[:q])
      .by_category(params[:category_id])
      .by_type(params[:transaction_type])
      .date_from(params[:date_from])
      .date_to(params[:date_to])
      .recent
  end

  def transaction_params
    params.require(:payment).permit(:name, :amount, :transaction_type, :occurred_at, :notes)
  end

  def assign_scoped_categories(transaction)
    raw_ids = Array(params.dig(:payment, :category_ids)).reject(&:blank?)
    transaction.categories = current_user.categories.where(id: raw_ids)
  end
end
