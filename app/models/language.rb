class Language < ApplicationRecord
  has_many :contents, dependent: :nullify

  validates :name, :name_ar, presence: true, length: { maximum: 255 }

  def self.with_contents_count
    left_joins(:contents)
      .select("languages.*, COUNT(contents.id) AS contents_count")
      .group("languages.id")
  end

  def self.find_with_contents(id, page)
    language = find(id)
    per_page = 10
    page = [ page.to_i, 1 ].max
    total_count = language.contents.count
    total_pages = [ (total_count.to_f / per_page).ceil, 1 ].max
    contents = language.contents.limit(per_page).offset((page - 1) * per_page)

    [ language, contents, page, total_count, total_pages ]
  end

  def arabic?
    name.to_s.downcase == "arabic"
  end
end
