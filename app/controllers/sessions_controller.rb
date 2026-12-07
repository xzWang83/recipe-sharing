class SessionsController < ApplicationController
  rate_limit to: 10, within: 3.minutes, only: :create

  def new
  end

  def create
    credentials = params.expect(session: %i[email password])
    user = User.authenticate_by(email: credentials[:email].to_s, password: credentials[:password].to_s)
    if user
      sign_in(user)
      redirect_to root_path, notice: "You are logged in."
    else
      flash.now[:alert] = "Email or password is incorrect."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, status: :see_other, notice: "You are logged out."
  end
end
