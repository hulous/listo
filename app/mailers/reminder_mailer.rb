class ReminderMailer < ApplicationMailer
  def due_tomorrow
    @user = params[:user]
    @date = Date.parse(params[:date])
    @tasks = @user.remindable_tasks(@date).includes(:list).order("lists.name", :position).references(:list)
    return if @tasks.empty? # tasks were completed since the job ran: send nothing

    @unsubscribe_url = unsubscribe_url(token: @user.generate_token_for(:unsubscribe))
    # One-click unsubscribe for mail clients (RFC 8058).
    headers["List-Unsubscribe"] = "<#{@unsubscribe_url}>"
    headers["List-Unsubscribe-Post"] = "List-Unsubscribe=One-Click"

    I18n.with_locale(@user.locale) do
      mail(
        to: @user.email,
        subject: t(".subject", count: @tasks.size)
      )
    end
  end
end
