class Api::V1::ListsController < Api::V1::BaseController
  before_action :set_list, only: %i[show update destroy]

  # GET /api/v1/lists
  def index
    @lists = paginate(policy_scope(List).alphabetical.includes(:owner, :memberships).strict_loading)
  end

  # GET /api/v1/lists/:id
  def show; end

  # POST /api/v1/lists
  def create
    @list = authorize current_user.owned_lists.build(list_params)
    @list.save!

    render(:show, status: :created, location: api_v1_list_url(@list))
  end

  # PATCH /api/v1/lists/:id
  def update
    @list.update!(list_params)

    render(:show)
  end

  # DELETE /api/v1/lists/:id
  def destroy
    @list.destroy!

    head(:no_content)
  end

  private

  def set_list
    @list = authorize policy_scope(List).find(params[:id])
  end

  def list_params
    params.expect(list: [ :name ])
  end
end
