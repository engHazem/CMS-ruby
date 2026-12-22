class ContentsController < ApplicationController
  before_action :set_content, only: %i[show edit update]
  before_action :load_form_data, only: %i[new edit]

  def index
    @languages = Language.with_contents_count

    respond_to do |format|
      format.html
      format.json { render json: { languages: @languages } }
    end
  end

  def by_language
    @language, @contents, @page, @total_count, @total_pages = Language.find_with_contents(params[:id], params[:page])

    respond_to do |format|
      format.html
      format.json { render json: { language: @language, contents: @contents } }
    end
  end

  def show
    @translations = @content.related_translations

    respond_to do |format|
      format.html
      format.json { render json: { content: @content, translations: @translations } }
    end
  end

  def new
    @content = Content.new
  end

  def edit
  end

  def create
    @content = Content.new(content_params)

    if @content.save
      redirect_to root_path, notice: "Content created successfully"
    else
      load_form_data
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @content.update(content_params)
      redirect_to @content, notice: "Content updated successfully"
    else
      load_form_data
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    Content.destroy(params[:id])
    redirect_to root_path, notice: "Content deleted successfully"
  end

  private

  def set_content
    @content = Content.find_with_language(params[:id])
  end

  def load_form_data
    @languages, @arabic_books = Content.form_data(@content&.id)
  end

  def content_params
    params.require(:content).permit(
      :name,
      :name_ar,
      :description,
      :description_ar,
      :language_id,
      :translated_id,
      :uploaded_image
    )
  end
end
