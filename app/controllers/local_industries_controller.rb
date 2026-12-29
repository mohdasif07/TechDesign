class LocalIndustriesController < ApplicationController
  def show
    @location = LocalIndustryPage.find!(params[:city], params[:industry])
    render "locations/show"
  rescue LocalIndustryPage::NotFound
    raise ActionController::RoutingError, "Not Found"
  end
end