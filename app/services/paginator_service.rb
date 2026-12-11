# Minimal offset pagination. A dependency such as pagy is a fine alternative;
# this keeps the moving parts visible and needs no extra gem.
class PaginatorService
  attr_reader :page, :per_page

  def initialize(scope, page:, per_page: 25)
    @scope = scope
    @per_page = per_page
    @page = [ page.to_i, 1 ].max
  end

  def records
    @records ||= @scope.limit(per_page).offset(offset)
  end

  def offset
    (page - 1) * per_page
  end

  def total_count
    @total_count ||= @scope.count
  end

  def total_pages
    [ (total_count.to_f / per_page).ceil, 1 ].max
  end

  def previous_page
    page - 1 if page > 1
  end

  def next_page
    page + 1 if page < total_pages
  end

  def many_pages?
    total_pages > 1
  end
end
