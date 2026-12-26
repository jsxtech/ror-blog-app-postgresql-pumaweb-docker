class CategoriesController < ApplicationController
  before_action :require_login

  def index
    # Count inside the subquery so categories with no visible posts still appear.
    counts = Post.visible_to(current_user).where("posts.category_id = categories.id").select("COUNT(*)")
    @categories = Category.select("categories.*, (#{counts.to_sql}) AS posts_count").order(:name)
  end

  def new
    @category = Category.new
  end

  def create
    @category = Category.new(category_params)
    if @category.save
      redirect_to categories_path, notice: 'Category created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def category_params
    params.require(:category).permit(:name)
  end
end
