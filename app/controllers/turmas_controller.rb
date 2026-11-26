require "csv"

class TurmasController < ApplicationController
  before_action :set_turma, only: %i[show edit update destroy exportar]

  def index
    @turmas = Turma.order(:nome)
  end

  def show
    @alunos = @turma.alunos.order(:nome)
    @atividades = @turma.atividades.order(inicio: :desc)
  end

  def exportar
    alunos = @turma.alunos.order(:nome).includes(presencas: :atividade)
    csv = CSV.generate(col_sep: ";", row_sep: "\r\n") do |arquivo|
      arquivo << ["Turma", "Série", "Curso", "Aluno", "NFC", "Situação", "Atividade", "Início da atividade", "Presença registrada em", "Origem"]
      alunos.each do |aluno|
        presencas = aluno.presencas.sort_by(&:registrada_em)
        presencas = [nil] if presencas.empty?
        presencas.each do |presenca|
          valores = [@turma.nome, @turma.serie, @turma.curso, aluno.nome, aluno.nfc_uid,
                     aluno.ativo? ? "Ativo" : "Inativo", presenca&.atividade&.nome,
                     presenca&.atividade&.inicio&.strftime("%d/%m/%Y %H:%M:%S"),
                     presenca&.registrada_em&.strftime("%d/%m/%Y %H:%M:%S"), presenca&.origem]
          arquivo << valores.map { |valor| valor.to_s.match?(/\A[\s]*[=+@\-\t\r]/) ? "'#{valor}" : valor }
        end
      end
    end
    send_data "\uFEFF#{csv}", filename: "turma-#{@turma.id}.csv", type: "text/csv; charset=utf-8", disposition: "attachment"
  end

  def new
    @turma = Turma.new
  end

  def create
    @turma = Turma.new(turma_params)

    if @turma.save
      redirect_to @turma, notice: "Turma cadastrada com sucesso."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @turma.update(turma_params)
      redirect_to @turma, notice: "Turma atualizada com sucesso."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @turma.destroy
    redirect_to turmas_path, notice: "Turma removida."
  end

  private

  def set_turma
    @turma = Turma.find(params[:id])
  end

  def turma_params
    params.require(:turma).permit(
      :nome,
      :serie,
      :curso,
      :ativa
    )
  end
end
