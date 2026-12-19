extends Node
# Translate the title labels when they enter the menu. Keep every saved slug intact.
const CAPITULOS = {
	"intro": "Introdução", "files": "Arquivos", "branches": "Branches",
	"merge": "União de branches", "index": "Índice", "remotes": "Repositórios remotos",
	"changing-the-past": "Mudando o passado", "shit-happens": "Quando algo dá errado",
	"workflows": "Fluxos de trabalho", "bisect": "Busca com bisect",
	"stash": "Mudanças temporárias", "tags": "Tags", "sandbox": "Modo livre",
	"low-level": "Por dentro do Git"
}
const MENU = {
	"Undo": "Desfazer", "Redo": "Refazer", "Cut": "Recortar", "Copy": "Copiar",
	"Paste": "Colar", "Select All": "Selecionar tudo", "Clear": "Limpar",
	"Delete": "Excluir", "Cancel": "Cancelar", "Close": "Fechar",
	"Select all": "Selecionar tudo", "Clear All": "Limpar tudo"
}

func _ready():
	var traducao = Translation.new()
	traducao.locale = "pt_BR"
	for item in MENU:
		traducao.add_message(item, MENU[item])
	TranslationServer.add_translation(traducao)
	TranslationServer.set_locale("pt_BR")
	get_tree().connect("node_added", self, "_texto_local")

func _texto_local(node):
	if node is Label and node.get_parent() and node.get_parent().name == "Levels":
		if CAPITULOS.has(node.text):
			node.text = CAPITULOS[node.text]
	elif node is Label and node.name == "Label" and node.get_parent() and node.get_parent().name == "RepoVis":
		call_deferred("_nome_remoto",node)

func _nome_remoto(rotulo):
	if not is_instance_valid(rotulo):
		return
	var nomes = {"friend":"Amigo", "teacher":"Professor", "team":"Equipe", "sidekick":"Parceiro", "goal":"Objetivo"}
	if nomes.has(rotulo.text):
		rotulo.text = nomes[rotulo.text] + " (" + rotulo.text + ")"

