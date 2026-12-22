require "fileutils"
require "securerandom"

class Content < ApplicationRecord
  ALLOWED_IMAGE_EXTENSIONS = %w[.jpg .jpeg .png .webp].freeze
  MAX_IMAGE_SIZE = 2.megabytes

  belongs_to :language, optional: true
  belongs_to :translated, class_name: "Content", optional: true
  has_many :translations, class_name: "Content", foreign_key: :translated_id, dependent: :nullify

  attr_accessor :uploaded_image

  before_validation :clear_arabic_fields, if: :arabic?
  before_save :save_uploaded_image, if: -> { uploaded_image.present? }
  after_destroy :delete_image_file

  validates :name, presence: true, length: { maximum: 255 }
  validates :name_ar, presence: true, length: { maximum: 255 }, unless: :arabic?
  validates :language_id, presence: true
  validate :language_must_exist
  validate :valid_arabic_book, unless: :arabic?
  validate :valid_uploaded_image

  def self.find_with_language(id)
    includes(:language).find(id)
  end

  def self.arabic_books(exclude_id = nil)
    books = joins(:language)
      .where(translated_id: nil)
      .where("LOWER(languages.name) = ?", "arabic")
      .order(:name)

    exclude_id.present? ? books.where.not(id: exclude_id) : books
  end

  def self.form_data(exclude_id = nil)
    [ Language.all, arabic_books(exclude_id) ]
  end

  def related_translations
    parent_id = translated_id || id

    Content.includes(:language)
      .where("id = ? OR translated_id = ?", parent_id, parent_id)
      .where.not(id: id)
  end

  def image_url
    image_path.present? ? "/#{image_path}" : "/images/defaultbook.webp"
  end

  def arabic?
    language&.arabic? || false
  end

  private

  def clear_arabic_fields
    self.name_ar = nil
    self.description_ar = nil
    self.translated_id = nil
  end

  def language_must_exist
    return if language_id.blank?

    unless Language.exists?(id: language_id)
      errors.add(:language_id, "must refer to an existing language")
    end
  end

  def valid_arabic_book
    if translated_id.blank?
      errors.add(:translated_id, "Please select an Arabic book to link this translation to.")
      return
    end

    unless Content.arabic_books(id).exists?(id: translated_id)
      errors.add(:translated_id, "The selected Arabic book is invalid.")
    end
  end

  def valid_uploaded_image
    return if uploaded_image.blank?

    ext = File.extname(uploaded_image.original_filename.to_s).downcase
    unless ALLOWED_IMAGE_EXTENSIONS.include?(ext)
      errors.add(:uploaded_image, "must be a JPG, JPEG, PNG, or WEBP image")
    end

    if uploaded_image.size > MAX_IMAGE_SIZE
      errors.add(:uploaded_image, "must be 2MB or smaller")
    end
  end

  def save_uploaded_image
    delete_image_file if image_path.present?

    ext = File.extname(uploaded_image.original_filename.to_s).downcase
    relative_path = File.join("uploads", "contents", "#{SecureRandom.hex(16)}#{ext}")
    full_path = Rails.root.join("public", relative_path)

    FileUtils.mkdir_p(File.dirname(full_path))
    File.binwrite(full_path, uploaded_image.read)

    self.image_path = relative_path
    self.uploaded_image = nil
  end

  def delete_image_file
    return if image_path.blank?

    full_path = Rails.root.join("public", image_path)
    File.delete(full_path) if File.exist?(full_path)
  end
end
