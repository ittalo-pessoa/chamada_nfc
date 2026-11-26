class RelatoriosController < ApplicationController
  def index
    @atividades = Atividade.left_joins(:presencas)
      .select("atividades.*, COUNT(presencas.id) AS total_presencas")
      .group("atividades.id")
      .order(inicio: :desc)
      .page(params[:page]).per(10)

    @leituras_nfc = Presenca.where(atividade_id: @atividades.map(&:id), origem: "nfc")
      .group(:atividade_id).pluck(:atividade_id, Arel.sql("COUNT(*)"), Arel.sql("MIN(registrada_em)"), Arel.sql("MAX(registrada_em)"))
      .to_h { |id, quantidade, primeira, ultima| [id, { quantidade: quantidade, primeira: primeira, ultima: ultima }] }
    @maior_intervalo = @leituras_nfc.values.filter_map { |leitura| leitura[:ultima] - leitura[:primeira] if leitura[:quantidade] >= 2 }.max.to_f
  end
end
