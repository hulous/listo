class ListChannel < ApplicationCable::Channel
  def subscribed
    list = List.find_by(id: params[:list_id])
    reject unless list&.role_for(current_user)

    stream_for list
  end
end
