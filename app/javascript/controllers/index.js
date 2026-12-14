// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "controllers/application"
import { lazyLoadControllersFrom } from "@hotwired/stimulus-loading"
// cada controller só carrega quando a página tem um elemento que usa ele
lazyLoadControllersFrom("controllers", application)
