class BlogPostsController < ApplicationController
  def index
    @region = BlogPost.region_for(params[:region])
    @posts = BlogPost.live.in_region(@region).with_attached_hero_image
  end

  def show
    @post = BlogPost.live.with_rich_text_body_and_embeds.with_attached_hero_image
                    .includes(:travel_tip, promoted_tours: :tour).find_by!(slug: params[:slug])
  end
end
