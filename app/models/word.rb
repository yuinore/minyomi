# frozen_string_literal: true

# == Schema Information
#
# Table name: words
#
#  id            :bigint           not null, primary key
#  last_voted_at :datetime
#  name          :string(255)
#  slug          :string(255)
#  tags          :text(65535)
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#
# Indexes
#
#  index_words_on_created_at     (created_at)
#  index_words_on_last_voted_at  (last_voted_at)
#  index_words_on_name           (name) UNIQUE
#  index_words_on_slug           (slug) UNIQUE
#  index_words_on_updated_at     (updated_at)
#
class Word < ApplicationRecord
  has_many :choices, -> { order(:id) }, dependent: :destroy, inverse_of: :word

  # NAME_CHARS_REGEX      = %r{[ A-Za-z0-9.,_+#/@-]*}
  # NAME_FIRST_LAST_REGEX = %r{[A-Za-z0-9.,_+#/@-]}
  # TAG_CHARS_REGEX       = /[A-Za-z0-9_ぁ-んァ-ヶー一-龠]+/
  # NAME_REGEX = /\A#{NAME_FIRST_LAST_REGEX}(#{NAME_CHARS_REGEX}#{NAME_FIRST_LAST_REGEX})?\z/

  # 許容する文字種は要検討
  #   '+' => C++ を単語名やタグに使いたい
  #   '#' => C# を単語名やタグに使いたいが、タグは混乱を招く可能性がある（要検討）
  #   '/' =?> TCP/IP を単語名やタグに使いたい
  NAME_REGEX = %r{\A[A-Za-z0-9., _+#/@-]+\z}
  TAG_CHARS_REGEX = /[A-Za-z0-9_ぁ-んァ-ヶー一-龠]+/
  TAGS_REGEX = /\A(|(##{TAG_CHARS_REGEX})( ##{TAG_CHARS_REGEX})*)\z/
  validates :name, format: { with: NAME_REGEX }, length: { maximum: 100 }, on: :create
  validates :tags, format: { with: TAGS_REGEX }, length: { maximum: 100 }
  validates :slug, length: { minimum: 1, maximum: 120 }

  def tags_array
    tags.split(' ').map { |x| x.delete_prefix('#') }
  end

  def recommend
    Word.recommend(choices, id)
  end

  def self.recommend(choices, word_id = -1)
    # ここから最適化してない処理（バッチ処理にしないと重いかも）
    choice_ids = choices.map(&:id)

    user_ids = Vote.where(choice_id: choice_ids).pluck(:user_id).compact
    sessions = Vote.where(choice_id: choice_ids).pluck(:session).compact

    vote_counts = Vote.where(user_id: user_ids).or(Vote.where(session: sessions)).group(:choice_id).count

    all_words = Word.all.index_by(&:id)
    all_choices = Choice.all.index_by(&:id)

    counts = Hash.new { 0 }

    vote_counts.each do |k, v|
      counts[all_choices[k].word_id] += v
    end

    counts_sorted = counts.sort_by { |k, v| -v }.filter { |k, v| v >= 3 }.reject { |k, v| k == word_id }.take(10)

    counts_sorted.map { |k, v| { word: all_words[k], count: v } }
  end
end
