const ingredientFields = document.querySelector("[data-ingredients]");

if (ingredientFields) {
  const rows = ingredientFields.querySelector("[data-ingredient-rows]");
  const template = ingredientFields.querySelector("template");
  const addButton = ingredientFields.querySelector("[data-add-ingredient]");
  let nextIndex = rows.children.length;

  addButton.hidden = false;
  rows.querySelectorAll("[data-remove-ingredient]").forEach(button => { button.hidden = false; });

  addButton.addEventListener("click", () => {
    rows.insertAdjacentHTML("beforeend", template.innerHTML.replaceAll("NEW_ROW", String(nextIndex++)));
    const row = rows.lastElementChild;
    row.querySelector("[data-remove-ingredient]").hidden = false;
    row.querySelector("input").focus();
  });

  rows.addEventListener("click", event => {
    const button = event.target.closest("[data-remove-ingredient]");
    if (button) {
      button.closest(".ingredient-row").remove();
      addButton.focus();
    }
  });
}
