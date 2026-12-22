class LanguagesController < ApplicationController
  def new
    @language = Language.new
  end

  def create
    @language = Language.new(language_params)

    if @language.save
      redirect_to root_path, notice: "Language created successfully"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    Language.destroy(params[:id])
    redirect_to root_path, notice: "Language deleted successfully"
  end

  private

  def language_params
    params.require(:language).permit(:name, :name_ar)
  end
end
