class ClinicsController < ApplicationController

  def index
    if params[:query].present?
      @clinics = Clinic.search_by_clinic(params[:query])
    else
      @clinics = Clinic.all
    end
  end

  def show
    @clinic = Clinic.find(params[:id])
  end

  def new
    set_user
    @clinic = Clinic.new
    @fields = ["emergency care", "surgery", "dentistry", "dermatology", "oncology", "internal medicine", "ophthalmology"]
    @languages = ["English", "日本語", "Português"]
  end

  def edit
    @clinic = Clinic.find(params[:id])
  end

  def create
    if current_user.clinic.present?
      redirect_to user_chats_path, alert: "You already have a clinic"
      return
    end

    @clinic = current_user.build_clinic(clinic_params)

      if @clinic.save
        redirect_to user_chats_path, notice: "Clinic was registered successfully"
      else
        render :new, status: :unprocessable_entity
      end
  end

  def update
    @clinic = Clinic.find(params[:id])
    if @clinic.update(clinic_params)
      redirect_to @clinic, notice: "Clinic was updated"
    else
      render :new, status: :unprocessable_entity
    end

  end

  def destroy
    @clinic = Clinic.find(params[:id])
    @clinic.destroy
  end

  private

  def clinic_params
    params.require(:clinic).permit(:clinic_name, :contact, :address, :species, field: [], languages: [])
  end

  def set_user
    @user = User.find(params[:user_id])

    if @user != current_user
      redirect_to root_path, alert: "Unauthorized access."
    end
  end
end
