class LocalIndustryPage
  include ActiveModel::Model
  include ActiveModel::Attributes

  class NotFound < StandardError; end

  INDUSTRY_SLUGS = %w[
    medical-store-website
    clinic-website
    school-website
    restaurant-website
  ].freeze

  INDUSTRY_META = {
    "medical-store-website" => {
      service_type: "Medical Store Website Development",
      related_heading: "Medical store websites across UP & Noida",
      default_cta: "Get a Medical Store Website Quote"
    },
    "clinic-website" => {
      service_type: "Clinic & Hospital Website Development",
      related_heading: "Clinic & hospital websites across UP & Noida",
      default_cta: "Get a Clinic Website Quote"
    },
    "school-website" => {
      service_type: "School & Education Website Development",
      related_heading: "School websites across UP & Noida",
      default_cta: "Get a School Website Quote"
    },
    "restaurant-website" => {
      service_type: "Restaurant Website Development",
      related_heading: "Restaurant websites across UP & Noida",
      default_cta: "Get a Restaurant Website Quote"
    }
  }.freeze

  attribute :city_slug, :string
  attribute :industry_slug, :string
  attribute :city, :string
  attribute :state, :string, default: "Uttar Pradesh"
  attribute :meta_title, :string
  attribute :meta_description, :string
  attribute :meta_keywords, :string
  attribute :h1, :string
  attribute :intro, :string
  attribute :cta_label, :string
  attribute :sections, default: -> { [] }
  attribute :process, default: -> { [] }
  attribute :benefits, default: -> { [] }
  attribute :faqs, default: -> { [] }
  attribute :related_service_slugs, default: -> { [] }
  attribute :related_city_slugs, default: -> { [] }

  class << self
    def all
      @all ||= load_pages
    end

    def reload!
      @all = nil
      all
    end

    def for_city(city_slug)
      all.select { |page| page.city_slug == city_slug.to_s }
    end

    def for_industry(industry_slug)
      all.select { |page| page.industry_slug == industry_slug.to_s }
    end

    def find!(city_slug, industry_slug)
      page = all.find do |item|
        item.city_slug == city_slug.to_s && item.industry_slug == industry_slug.to_s
      end
      raise NotFound unless page

      page
    end

    private

    def load_pages
      paths = [Rails.root.join("config/local_industry_pages.yml")]
      paths.concat(Dir[Rails.root.join("config/local_industry_pages/*.yml")].sort)
      paths.flat_map do |path|
        file = path.to_s
        next [] unless File.exist?(file)

        YAML.load_file(file).fetch("pages", [])
      end.map { |attrs| new(attrs) }
    end
  end

  def industry?
    true
  end

  def interior?
    false
  end

  def web?
    true
  end

  def hub_path
    "/web-development"
  end

  def hub_url_path
    hub_path
  end

  def path
    "#{hub_path}/#{city_slug}/#{industry_slug}"
  end

  def hub_label
    "Web Development"
  end

  def contact_service_label
    "IT Development"
  end

  def industry_meta
    INDUSTRY_META.fetch(industry_slug, INDUSTRY_META.values.first)
  end

  def schema_service_type
    industry_meta[:service_type]
  end

  def related_cities_heading
    industry_meta[:related_heading]
  end

  def default_cta_label
    industry_meta[:default_cta]
  end

  def cta_text
    cta_label.presence || default_cta_label
  end

  def parent_city_page
    LocationPage.find!("web", city_slug)
  rescue LocationPage::NotFound
    nil
  end

  def related_services
    related_service_slugs.filter_map do |service_slug|
      ServicePage.all.find { |page| page.slug == service_slug && page.division == "it" }
    end
  end

  def related_cities
    related_city_slugs.filter_map do |slug|
      self.class.find!(slug, industry_slug)
    rescue NotFound
      nil
    end
  end

  def related_portfolio_items
    PortfolioItem.all.first(0)
  end

  def service_area_label
    "#{city}, #{state}"
  end
end