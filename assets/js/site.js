// Opens and closes the menu. aria-expanded holds the state; _sass/_navigation.scss shows or hides to match.
(() => {
  const menuButton = document.querySelector(".menu-toggle");
  const submenuButtons = [...document.querySelectorAll(".submenu-toggle")];

  const isOpen = (button) => button.getAttribute("aria-expanded") === "true";
  const setOpen = (button, open) => button.setAttribute("aria-expanded", open);
  const closeSubmenus = () => submenuButtons.forEach((button) => setOpen(button, false));

  const toggleSubmenu = (button) => {
    const open = !isOpen(button);
    closeSubmenus();
    setOpen(button, open);
  };

  const closeInnermost = () => {
    const button = submenuButtons.find(isOpen) || [menuButton].find(isOpen);
    if (!button) return;

    setOpen(button, false);
    button.focus();
  };

  menuButton.addEventListener("click", () => setOpen(menuButton, !isOpen(menuButton)));
  submenuButtons.forEach((button) => button.addEventListener("click", () => toggleSubmenu(button)));
  document.addEventListener("keydown", (event) => event.key === "Escape" && closeInnermost());
  document.addEventListener("click", (event) => event.target.closest(".site-nav") || closeSubmenus());
})();
