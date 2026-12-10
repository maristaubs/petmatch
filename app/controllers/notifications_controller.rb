class NotificationsController < ApplicationController
  def index
    @notifications = current_user.notifications.order(created_at: :desc)
  end

  # clicar no aviso: marca como lido e leva para o match
  def update
    @notification = current_user.notifications.find(params[:id])
    @notification.update(lida: true)
    redirect_to match_path(@notification.match)
  end

  def ler_todas
    current_user.notifications.where(lida: false).update_all(lida: true)
    redirect_back fallback_location: notifications_path
  end
end
