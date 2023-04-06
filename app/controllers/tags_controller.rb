# frozen_string_literal: true

class TagsController < ApplicationController
  skip_before_action :check_logged_in, only: [:index, :show]

  def index
    list = []

    Word.all.each do |w|
      w.tags_array.each do |t|
        list << ["##{t}", w]
      end
    end

    @search_query = nil
    @words_index_by_tags = list.group_by(&:first).map { |k, v| [k, v.map(&:last)] }.sort_by(&:first).to_h

    return render 'show'
  end

  def show
    tag = params[:id]
    q1 = Word.where("tags LIKE ?", "%##{tag}")
    q2 = Word.where("tags LIKE ?", "%##{tag} %")
    words = q1.or(q2).to_a

    @search_query = "##{tag}"
    @words_index_by_tags = { "##{tag}" => words }
  end
end
