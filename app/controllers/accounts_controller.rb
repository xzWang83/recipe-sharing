class AccountsController < ApplicationController
  def new
    @user = User.new
  end

  def create
    @user = User.new(params.expect(user: %i[name email password password_confirmation]))
    if @user.save
      sign_in(@user)
      redirect_to root_path, notice: "Welcome, #{@user.name}!"
    else
      render :new, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    @user.errors.add(:email, :taken)
    render :new, status: :unprocessable_entity
  end
end
