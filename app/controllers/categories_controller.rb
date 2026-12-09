class CategoriesController < ApplicationController
  before_action :set_category, only: %i[show edit update destroy]

  def index
    @categories = current_user.categories.ordered
    @monthly_spent = Category.monthly_expense_totals_for(current_user)
    @monthly_counts = Category.monthly_transaction_counts_for(current_user)
  end

  def show
    @payments = @category.payments.where(author: current_user).includes(:categories).recent
    @monthly_spent = @category.monthly_spent
    @utilization = @category.utilization_percentage(@monthly_spent)
    @status = @category.budget_status(@monthly_spent)
    @total_sum = @payments.sum(:amount)
  end

  def new
    @category = current_user.categories.build(
      icon: Category::ICON_PRESETS.first,
      color_accent: Category::COLOR_PRESETS.first,
      monthly_budget: 500
    )
  end

  def edit; end

  def create
    @category = current_user.categories.build(category_params)
    if @category.save
      redirect_to categories_path, notice: t('flash.category_created')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @category.update(category_params)
      redirect_to category_path(@category), notice: t('flash.category_updated')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @category.destroy
    redirect_to categories_path, notice: t('flash.category_deleted')
  end

  private

  def set_category
    @category = current_user.categories.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name, :icon, :color_accent, :monthly_budget)
  end
end
