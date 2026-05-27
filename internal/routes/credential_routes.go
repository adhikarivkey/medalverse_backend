package routes

import (
	"medalverse-be/internal/handlers"
	"medalverse-be/internal/repositories"
	"medalverse-be/internal/services"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

func setupCredentialRoutes(v1 *gin.RouterGroup, protected *gin.RouterGroup, db *gorm.DB) {
	repo := repositories.NewCredentialRepository(db)
	svc := services.NewCredentialService(repo)
	h := handlers.NewCredentialHandler(svc)

	// Public: allows opening shared links for PUBLIC credentials.
	publicCredentials := v1.Group("/credentials")
	{
		publicCredentials.GET("/:id", h.GetPublic)
	}

	credentials := protected.Group("/credentials")
	{
		credentials.GET("", h.List)
		credentials.POST("", h.Create)
		credentials.PUT("/:id", h.Update)
		credentials.DELETE("/:id", h.Delete)
	}
}
