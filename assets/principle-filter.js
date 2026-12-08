document.addEventListener("DOMContentLoaded", () => {
  const chooser = document.querySelector(".principle-chooser");
  const contributions = document.querySelectorAll("#contribution-links li[data-principles]");
  if (!chooser || !contributions.length) return;
  const select = chooser.querySelector("select");
  function filterContributions() {
    for (const item of contributions) {
      item.hidden = Boolean(select.value) && !item.dataset.principles.split(" ").includes(select.value);
    }
    const empty = document.querySelector(".no-principle-matches");
    empty.hidden = Array.from(contributions).some(item => !item.hidden);
  }
  select.addEventListener("change", filterContributions);
  chooser.hidden = false;
  filterContributions();
});
